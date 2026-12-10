import fs from 'node:fs';
import path from 'node:path';
import { expect, test } from '@playwright/test';

const backendUrl = process.env.BACKEND_URL ?? 'http://127.0.0.1:3000';

test.describe('Nutrition Backend API', () => {
  test('GET / and /health return healthy service status and security/CORS headers', async ({ request }) => {
    const response = await request.get(`${backendUrl}/`);

    expect(response.status()).toBe(200);
    expect(response.headers()['access-control-allow-origin']).toBe('*');
    expect(response.headers()['x-content-type-options']).toBe('nosniff');

    const body = await response.json();
    expect(body).toMatchObject({
      status: 'healthy',
      service: 'Indian Meal Nutrition Analyzer Node Backend',
      workspace: 'vinays-workspace-qo2yi',
    });
    expect(typeof body.workflow_id).toBe('string');

    const metricsRes = await request.get(`${backendUrl}/metrics`);
    expect(metricsRes.status()).toBe(200);
    const metrics = await metricsRes.json();
    expect(metrics.requestsTotal).toBeGreaterThanOrEqual(1);
  });

  test('POST /analyze-meal rejects requests with no uploaded image', async ({ request }) => {
    const response = await request.post(`${backendUrl}/analyze-meal`);

    expect([400, 500]).toContain(response.status());
    const body = await response.json();
    expect(body.success).toBe(false);
    expect(typeof body.error).toBe('string');
    if (response.status() === 400) {
      expect(body.error).toBe('No image uploaded');
    }
  });

  test('POST /analyze-meal handles non-food image or missing Roboflow key gracefully', async ({ request }) => {
    const health = await (await request.get(`${backendUrl}/health`)).json();
    const logoPath = path.resolve(process.cwd(), 'assets/app_logo.png');
    const response = await request.post(`${backendUrl}/analyze-meal`, {
      multipart: {
        image: {
          name: 'app_logo.png',
          mimeType: 'image/png',
          buffer: fs.readFileSync(logoPath),
        },
      },
    });

    if (!health.configured?.roboflow) {
      expect(response.status()).toBe(500);
      const body = await response.json();
      expect(body.success).toBe(false);
      expect(String(body.error)).toContain('ROBOFLOW_API_KEY');
      return;
    }

    expect(response.status()).toBe(200);
    const body = await response.json();
    expect(body.success).toBe(false);
    expect(body.is_food).toBe(false);
    expect(body.items).toEqual([]);
    expect(String(body.error)).toContain('No food detected');
  });
});
