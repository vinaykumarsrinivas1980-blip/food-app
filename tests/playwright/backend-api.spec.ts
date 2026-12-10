import fs from 'node:fs';
import path from 'node:path';
import { expect, test } from '@playwright/test';

const backendUrl = process.env.BACKEND_URL ?? 'http://127.0.0.1:3000';

test.describe('Nutrition Backend API', () => {
  test('GET / returns healthy service status and CORS headers', async ({ request }) => {
    const response = await request.get(`${backendUrl}/`);

    expect(response.status()).toBe(200);
    expect(response.headers()['access-control-allow-origin']).toBe('*');

    const body = await response.json();
    expect(body).toMatchObject({
      status: 'healthy',
      service: 'Indian Meal Nutrition Analyzer Node Backend',
      workspace: 'vinays-workspace-qo2yi',
    });
    expect(typeof body.workflow_id).toBe('string');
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

  test('POST /analyze-meal returns success: false when uploaded image contains no food', async ({ request }) => {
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

    expect(response.status()).toBe(200);
    const body = await response.json();
    expect(body.success).toBe(false);
    expect(body.is_food).toBe(false);
    expect(body.items).toEqual([]);
    expect(String(body.error)).toContain('No food detected');
  });
});
