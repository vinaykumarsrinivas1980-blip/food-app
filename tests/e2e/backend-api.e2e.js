import fs from 'node:fs';
import path from 'node:path';
import { afterAll, beforeAll, describe, test } from '@e2e-dev/web';
import { expect } from 'e2e';
import { startBackendServer } from '../support/backend-harness.mjs';

/** @type {{ baseUrl: string; close: () => Promise<void> } | undefined} */
let backend;

describe('nutrition backend api', { tags: ['api'] }, () => {
  beforeAll(async () => {
    backend = await startBackendServer();
  });

  afterAll(async () => {
    await backend?.close();
  });

  test('GET / and /metrics report healthy service metadata', async () => {
    const response = await fetch(`${backend.baseUrl}/`);
    expect(response.status).toBe(200);
    expect(response.headers.get('access-control-allow-origin')).toBe('*');

    const body = await response.json();
    expect(body).toMatchObject({
      status: 'healthy',
      service: 'Indian Meal Nutrition Analyzer Node Backend',
      workspace: 'vinays-workspace-qo2yi',
    });

    const metricsRes = await fetch(`${backend.baseUrl}/metrics`);
    expect(metricsRes.status).toBe(200);
  });

  test('POST /analyze-meal rejects requests without an image', async () => {
    const response = await fetch(`${backend.baseUrl}/analyze-meal`, {
      method: 'POST',
    });

    expect([400, 500]).toContain(response.status);
    const body = await response.json();
    expect(body.success).toBe(false);
    expect(typeof body.error).toBe('string');
  });

  test('POST /analyze-meal handles non-food image or unconfigured API key gracefully', async () => {
    const health = await (await fetch(`${backend.baseUrl}/health`)).json();
    const logoBytes = fs.readFileSync(path.resolve(process.cwd(), 'assets/app_logo.png'));
    const form = new FormData();
    form.append('image', new Blob([logoBytes], { type: 'image/png' }), 'app_logo.png');

    const response = await fetch(`${backend.baseUrl}/analyze-meal`, {
      method: 'POST',
      body: form,
    });

    if (!health.configured?.roboflow) {
      expect(response.status).toBe(500);
      const body = await response.json();
      expect(body.success).toBe(false);
      return;
    }

    expect(response.status).toBe(200);
    const body = await response.json();
    expect(body.success).toBe(false);
    expect(body.is_food).toBe(false);
    expect(body.items).toEqual([]);
  });
});
