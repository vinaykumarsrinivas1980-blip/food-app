import assert from "node:assert/strict";
import fs from "node:fs";
import http from "node:http";
import os from "node:os";
import path from "node:path";
import test from "node:test";

import { createApp } from "../server.js";

async function startTestServer(options = {}) {
  const uploadDir = fs.mkdtempSync(path.join(os.tmpdir(), "health-uploads-"));
  const app = createApp({ uploadDir, ...options });
  const server = http.createServer(app);
  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
  const { port } = server.address();
  const baseUrl = `http://127.0.0.1:${port}`;
  return {
    baseUrl,
    uploadDir,
    async close() {
      await new Promise((resolve) => server.close(resolve));
      fs.rmSync(uploadDir, { recursive: true, force: true });
    },
  };
}

test("GET /, /health, and /metrics report service health and telemetry", async () => {
  const srv = await startTestServer({
    env: { ROBOFLOW_API_KEY: "rf_test_key" },
  });
  try {
    const rootRes = await fetch(`${srv.baseUrl}/`);
    assert.equal(rootRes.status, 200);
    assert.equal(rootRes.headers.get("access-control-allow-origin"), "*");
    const rootJson = await rootRes.json();
    assert.equal(rootJson.status, "healthy");
    assert.equal(rootJson.configured.roboflow, true);
    assert.equal(rootJson.configured.geminiFallback, false);

    const healthRes = await fetch(`${srv.baseUrl}/health`);
    assert.equal(healthRes.status, 200);

    const metricsRes = await fetch(`${srv.baseUrl}/metrics`);
    assert.equal(metricsRes.status, 200);
    const metrics = await metricsRes.json();
    assert.ok(metrics.requestsTotal >= 2);
    assert.equal(metrics.analyzeMealTotal, 0);
  } finally {
    await srv.close();
  }
});

test("POST /analyze-meal returns 500 when ROBOFLOW_API_KEY is missing", async () => {
  const srv = await startTestServer({ env: {} });
  try {
    const res = await fetch(`${srv.baseUrl}/analyze-meal`, { method: "POST" });
    assert.equal(res.status, 500);
    const body = await res.json();
    assert.equal(body.success, false);
    assert.match(body.error, /ROBOFLOW_API_KEY/);
  } finally {
    await srv.close();
  }
});

test("POST /analyze-meal returns 400 when no image is uploaded", async () => {
  const srv = await startTestServer({
    env: { ROBOFLOW_API_KEY: "rf_test_key" },
  });
  try {
    const res = await fetch(`${srv.baseUrl}/analyze-meal`, { method: "POST" });
    assert.equal(res.status, 400);
    const body = await res.json();
    assert.equal(body.success, false);
    assert.equal(body.error, "No image uploaded");
  } finally {
    await srv.close();
  }
});

test("POST /analyze-meal returns parsed nutrition items and cleans up temp upload", async () => {
  const srv = await startTestServer({
    env: { ROBOFLOW_API_KEY: "rf_test_key" },
    fetchImpl: async () =>
      new Response(
        JSON.stringify({
          outputs: [
            {
              is_food: true,
              scale_reference: "assumed_plate",
              items: [
                { name: "Masala Dosa", calories_kcal: 330, estimated_weight_g: 180 },
              ],
              meal_totals: { total_calories_kcal: 330 },
            },
          ],
        }),
        { status: 200, headers: { "Content-Type": "application/json" } }
      ),
  });

  try {
    const form = new FormData();
    form.append("image", new Blob([Buffer.from([1, 2, 3])], { type: "image/jpeg" }), "meal.jpg");

    const res = await fetch(`${srv.baseUrl}/analyze-meal`, {
      method: "POST",
      body: form,
    });
    assert.equal(res.status, 200);
    const body = await res.json();
    assert.equal(body.success, true);
    assert.equal(body.items.length, 1);
    assert.equal(body.items[0].name, "Masala Dosa");
    assert.equal(fs.readdirSync(srv.uploadDir).length, 0);
  } finally {
    await srv.close();
  }
});

test("POST /analyze-meal falls back to Direct Gemini Vision when Roboflow errors", async () => {
  let callCount = 0;
  const srv = await startTestServer({
    env: {
      ROBOFLOW_API_KEY: "rf_test_key",
      GEMINI_API_KEY: "gemini_test_key",
    },
    fetchImpl: async (url) => {
      callCount += 1;
      if (url.includes("detect.roboflow.com")) {
        return new Response(JSON.stringify({ error: { message: "upstream down" } }), {
          status: 502,
          headers: { "Content-Type": "application/json" },
        });
      }
      return new Response(
        JSON.stringify({
          candidates: [
            {
              content: {
                parts: [
                  {
                    text: JSON.stringify({
                      items: [{ name: "Idli", calories_kcal: 120 }],
                      meal_totals: { total_calories_kcal: 120 },
                    }),
                  },
                ],
              },
            },
          ],
        }),
        { status: 200, headers: { "Content-Type": "application/json" } }
      );
    },
  });

  try {
    const form = new FormData();
    form.append("image", new Blob([Buffer.from([4, 5, 6])], { type: "image/jpeg" }), "meal.jpg");
    const res = await fetch(`${srv.baseUrl}/analyze-meal`, {
      method: "POST",
      body: form,
    });
    assert.equal(res.status, 200);
    const body = await res.json();
    assert.equal(callCount, 2);
    assert.equal(body.success, true);
    assert.equal(body.items[0].name, "Idli");

    const metricsRes = await fetch(`${srv.baseUrl}/metrics`);
    const metrics = await metricsRes.json();
    assert.equal(metrics.analyzeMealFallback, 1);
  } finally {
    await srv.close();
  }
});
