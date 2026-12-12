import express from "express";
import cors from "cors";
import helmet from "helmet";
import multer from "multer";
import dotenv from "dotenv";
import pino from "pino";
import { z } from "zod";
import fs from "fs";
import path from "path";
import { pathToFileURL } from "url";

dotenv.config();

const DEFAULT_WORKSPACE_NAME = "vinays-workspace-qo2yi";
const DEFAULT_WORKFLOW_ID = "indian-meal-nutrition-json-analyzer-1785338666664";
const MAX_UPLOAD_BYTES = 10 * 1024 * 1024;

const ALLOWED_IMAGE_MIME_TYPES = new Set([
  "image/jpeg",
  "image/jpg",
  "image/png",
  "image/webp",
  "image/heic",
  "image/heif",
  "application/octet-stream",
]);

const envSchema = z.object({
  PORT: z.coerce.number().int().min(1).max(65535).default(3000),
  ROBOFLOW_API_KEY: z.string().optional(),
  GEMINI_API_KEY: z.string().optional(),
  ROBOFLOW_WORKSPACE: z.string().min(1).default(DEFAULT_WORKSPACE_NAME),
  ROBOFLOW_WORKFLOW_ID: z.string().min(1).default(DEFAULT_WORKFLOW_ID),
  LOG_LEVEL: z
    .enum(["fatal", "error", "warn", "info", "debug", "trace", "silent"])
    .default("info"),
});

const uploadedFileSchema = z.object({
  path: z.string().min(1),
  size: z.number().int().positive(),
  mimetype: z
    .string()
    .refine((mime) => ALLOWED_IMAGE_MIME_TYPES.has(mime.toLowerCase()), {
      message: "Unsupported image MIME type.",
    }),
});

export const logger = pino({
  name: "indian-meal-nutrition-backend",
  level: process.env.LOG_LEVEL || "info",
});

export function logEvent(level, message, meta = {}) {
  const fn = typeof logger[level] === "function" ? logger[level].bind(logger) : logger.info.bind(logger);
  fn(meta, message);
}

export async function runDirectGeminiVision(
  base64Image,
  { apiKey, fetchImpl = fetch } = {}
) {
  if (!apiKey) return null;

  const prompt = `You are an expert Indian nutrition analyst and computer-vision food inspector trained on regional Indian cuisines including North Indian, South Indian, Bengali, Gujarati, Punjabi, Maharashtrian, street food, and common home-cooked meals.

Given one image of a plate, thali, bowl, cooking pot, or meal, analyze the visible food and return STRICT JSON ONLY. Do not include markdown fences, prose, comments, or explanations outside JSON.

TASKS:
1. Detect every distinct visible food item.
2. Classify each item by its most specific likely Indian dish name.
3. Estimate portion size and visible remaining weight using visual cues.
4. Convert volume to weight using reasonable Indian food density references.
5. Estimate calories and macros using IFCT 2017 or USDA style per 100g values.
6. Include uncertainty honestly.

SCALE AND WEIGHT RULES:
- If a reference object is visible, use it for scale and set scale_reference to detected_object.
- If no reference object is visible, assume a standard Indian thali plate of 26 to 28 cm diameter and set scale_reference to assumed_plate.
- Flatbreads: estimate as cylinder from diameter and average thickness.
- Curries or gravies in bowl: estimate from bowl diameter and fill height.

Return exactly this JSON shape:
{
  "scale_reference": "detected_object or assumed_plate",
  "reference_object": "string or null",
  "items": [
    {
      "name": "specific Indian dish name",
      "category": "grain, lentil, curry, bread, fried, dessert, beverage, salad, or other",
      "estimated_weight_g": number,
      "estimated_weight_range_g": [number, number],
      "calories_kcal": number,
      "protein_g": number,
      "carbs_g": number,
      "fat_g": number,
      "fiber_g": number,
      "confidence": "low, medium, or high",
      "notes": "string or null"
    }
  ],
  "meal_totals": {
    "total_weight_g": number,
    "total_calories_kcal": number,
    "total_protein_g": number,
    "total_carbs_g": number,
    "total_fat_g": number,
    "total_fiber_g": number
  },
  "disclaimer": "Estimates derived from visual portion analysis and standard Indian food composition tables (IFCT/USDA)."
}`;

  const candidateModels = ["gemini-2.5-flash", "gemini-1.5-flash", "gemini-2.0-flash"];
  for (const model of candidateModels) {
    try {
      const url = `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent?key=${apiKey}`;
      const response = await fetchImpl(url, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          contents: [
            {
              parts: [
                { text: prompt },
                { inline_data: { mime_type: "image/jpeg", data: base64Image } },
              ],
            },
          ],
          generationConfig: {
            temperature: 0.2,
            response_mime_type: "application/json",
          },
        }),
      });

      if (response.ok) {
        const body = await response.json();
        const candidate = body.candidates?.[0];
        const rawText = candidate?.content?.parts?.[0]?.text;
        if (rawText) {
          const parsed = JSON.parse(rawText.trim());
          const items = Array.isArray(parsed.items) ? parsed.items : [];
          const hasFood = parsed.is_food !== false && items.length > 0;
          return {
            success: hasFood,
            is_food: hasFood,
            ...(hasFood
              ? {}
              : {
                  error:
                    "No food detected in this image. Please upload a clear photo of your meal.",
                }),
            scale_reference: parsed.scale_reference || "assumed_plate",
            reference_object: parsed.reference_object || null,
            items,
            meal_totals: parsed.meal_totals || {
              total_weight_g: 0,
              total_calories_kcal: 0,
              total_protein_g: 0,
              total_carbs_g: 0,
              total_fat_g: 0,
              total_fiber_g: 0,
            },
            disclaimer:
              parsed.disclaimer ||
              "Estimates derived from visual portion analysis.",
          };
        }
      }
    } catch (e) {
      logEvent("warn", "Direct Gemini fallback model failed", {
        model,
        error: e.message,
      });
    }
  }
  return null;
}

export function createApp({
  fetchImpl = fetch,
  uploadDir = "uploads/",
  env = process.env,
  maxUploadBytes = MAX_UPLOAD_BYTES,
} = {}) {
  const parsedEnv = envSchema.parse(env);
  const app = express();
  const startedAt = Date.now();
  const workspaceName = parsedEnv.ROBOFLOW_WORKSPACE;
  const workflowId = parsedEnv.ROBOFLOW_WORKFLOW_ID;

  const metrics = {
    requestsTotal: 0,
    analyzeMealTotal: 0,
    analyzeMealSuccess: 0,
    analyzeMealFallback: 0,
    analyzeMealErrors: 0,
    unhandledErrors: 0,
  };

  if (!fs.existsSync(uploadDir)) {
    fs.mkdirSync(uploadDir, { recursive: true });
  }

  app.use(helmet({ crossOriginResourcePolicy: false }));
  // Enable full CORS for web browser clients (Flutter web on Edge/Chrome)
  app.use(cors({ origin: "*" }));
  app.use(express.json({ limit: "2mb" }));
  app.use((req, res, next) => {
    const start = Date.now();
    metrics.requestsTotal += 1;
    res.on("finish", () => {
      logEvent("info", "http_request", {
        method: req.method,
        path: req.path,
        status: res.statusCode,
        durationMs: Date.now() - start,
      });
    });
    next();
  });

  const upload = multer({
    dest: uploadDir,
    limits: { fileSize: maxUploadBytes },
  });

  const healthPayload = () => ({
    status: "healthy",
    service: "Indian Meal Nutrition Analyzer Node Backend",
    workspace: workspaceName,
    workflow_id: workflowId,
    uptimeSeconds: Math.floor((Date.now() - startedAt) / 1000),
    configured: {
      roboflow: Boolean(parsedEnv.ROBOFLOW_API_KEY),
      geminiFallback: Boolean(parsedEnv.GEMINI_API_KEY),
    },
  });

  app.get("/", (req, res) => {
    res.json(healthPayload());
  });

  app.get("/health", (req, res) => {
    res.json(healthPayload());
  });

  app.get("/metrics", (req, res) => {
    res.json({
      uptimeSeconds: Math.floor((Date.now() - startedAt) / 1000),
      ...metrics,
    });
  });

  app.post("/analyze-meal", upload.any(), async (req, res) => {
    metrics.analyzeMealTotal += 1;

    if (!parsedEnv.ROBOFLOW_API_KEY) {
      metrics.analyzeMealErrors += 1;
      return res.status(500).json({
        success: false,
        error: "ROBOFLOW_API_KEY environment variable is not configured.",
      });
    }

    const uploadedFile = req.file || (req.files && req.files[0]);
    if (!uploadedFile) {
      metrics.analyzeMealErrors += 1;
      return res.status(400).json({ success: false, error: "No image uploaded" });
    }

    const validatedFile = uploadedFileSchema
      .extend({
        size: z.number().int().positive().max(maxUploadBytes),
      })
      .safeParse(uploadedFile);
    if (!validatedFile.success) {
      metrics.analyzeMealErrors += 1;
      if (fs.existsSync(uploadedFile.path)) {
        fs.unlinkSync(uploadedFile.path);
      }
      return res.status(400).json({
        success: false,
        error: validatedFile.error.issues[0]?.message || "Invalid uploaded file.",
      });
    }

    try {
      const imageBuffer = fs.readFileSync(uploadedFile.path);
      const base64Image = imageBuffer.toString("base64");

      const response = await fetchImpl(
        `https://detect.roboflow.com/infer/workflows/${workspaceName}/${workflowId}`,
        {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
          },
          body: JSON.stringify({
            api_key: parsedEnv.ROBOFLOW_API_KEY,
            inputs: {
              image: {
                type: "base64",
                value: base64Image,
              },
            },
          }),
        }
      );

      const result = await response.json();

      if (!response.ok) {
        logEvent("warn", "Roboflow returned non-OK status", {
          status: response.status,
        });

        if (parsedEnv.GEMINI_API_KEY) {
          const directResult = await runDirectGeminiVision(base64Image, {
            apiKey: parsedEnv.GEMINI_API_KEY,
            fetchImpl,
          });
          if (directResult && directResult.success) {
            metrics.analyzeMealFallback += 1;
            metrics.analyzeMealSuccess += 1;
            return res.json(directResult);
          }
        }

        metrics.analyzeMealErrors += 1;
        let friendlyMessage =
          "Meal analysis failed. Please try again or use text entry.";

        const rawErrorStr =
          typeof result === "string" ? result : JSON.stringify(result);
        if (rawErrorStr.includes("max_tokens")) {
          friendlyMessage =
            "Gemini token limit reached (max_tokens). In your Roboflow workflow editor, increase max_tokens or change thinking_level to low for step 'meal_nutrition_analyzer'. You can also calculate nutrition instantly below using the Text & Portion entry.";
        } else if (result?.error && typeof result.error.message === "string") {
          friendlyMessage = result.error.message;
        }

        return res.status(response.status).json({
          success: false,
          error: friendlyMessage,
        });
      }

      const output = result.outputs?.[0] || result[0] || result;

      if (output.json_parse_error === true) {
        metrics.analyzeMealErrors += 1;
        return res.json({
          success: false,
          error: "Nutrition JSON could not be parsed.",
        });
      }

      const items = Array.isArray(output.items) ? output.items : [];
      const hasFood = output.is_food !== false && items.length > 0;

      if (!hasFood) {
        return res.json({
          success: false,
          is_food: false,
          error:
            "No food detected in this image. Please upload a clear photo of your meal.",
          scale_reference: output.scale_reference,
          reference_object: output.reference_object,
          items: [],
          meal_totals: output.meal_totals,
          disclaimer: output.disclaimer,
        });
      }

      metrics.analyzeMealSuccess += 1;
      return res.json({
        success: true,
        is_food: true,
        scale_reference: output.scale_reference,
        reference_object: output.reference_object,
        items,
        meal_totals: output.meal_totals,
        disclaimer: output.disclaimer,
      });
    } catch (err) {
      metrics.analyzeMealErrors += 1;
      logEvent("error", "analyze-meal failed", { error: err.message });
      return res.status(500).json({
        success: false,
        error: "Unable to analyze meal image right now. Please try again.",
      });
    } finally {
      if (uploadedFile && fs.existsSync(uploadedFile.path)) {
        try {
          fs.unlinkSync(uploadedFile.path);
        } catch (e) {
          logEvent("error", "Failed to delete temp file", {
            file: path.basename(uploadedFile.path),
            error: e.message,
          });
        }
      }
    }
  });

  app.use((req, res) => {
    res.status(404).json({
      success: false,
      error: `Route not found: ${req.method} ${req.path}`,
    });
  });

  app.use((err, req, res, _next) => {
    if (err instanceof multer.MulterError) {
      metrics.analyzeMealErrors += 1;
      const status = err.code === "LIMIT_FILE_SIZE" ? 413 : 400;
      const message =
        err.code === "LIMIT_FILE_SIZE"
          ? "Uploaded image exceeds the maximum allowed size."
          : err.message;
      logEvent("warn", "multer_upload_rejected", {
        code: err.code,
        path: req.path,
        status,
      });
      return res.status(status).json({ success: false, error: message });
    }

    if (err instanceof SyntaxError && "body" in err) {
      logEvent("warn", "invalid_json_body", { path: req.path });
      return res.status(400).json({
        success: false,
        error: "Invalid JSON request body.",
      });
    }

    metrics.unhandledErrors += 1;
    logEvent("error", "unhandled_request_error", {
      method: req.method,
      path: req.path,
      error: err?.message || "Unknown error",
    });
    return res.status(500).json({
      success: false,
      error: "Internal server error.",
    });
  });

  return app;
}

const isDirectExecution =
  process.argv[1] &&
  import.meta.url === pathToFileURL(path.resolve(process.argv[1])).href;

if (isDirectExecution) {
  const PORT = process.env.PORT || 3000;
  const app = createApp();
  // Bind to 0.0.0.0 to support both IPv4 (127.0.0.1) and IPv6 (::1) localhost resolutions
  app.listen(PORT, "0.0.0.0", () => {
    logEvent("info", "Node Express backend listening", { port: PORT });
  });
}
