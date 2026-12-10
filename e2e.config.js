import { web } from '@e2e-dev/web';

const externalUrl = process.env.APP_URL;

/** @type {import('e2e').E2EConfig} */
export default {
  tests: 'tests/e2e/**/*.e2e.js',
  timeout: 120_000,
  actionTimeout: 30_000,
  assertionTimeout: process.env.CI ? 15_000 : 5_000,
  targets: [
    {
      name: 'web',
      engine: web({ browser: 'chromium' }),
      app: externalUrl
        ? { url: externalUrl }
        : {
            url: 'http://127.0.0.1:0',
            command: {
              executable: 'node',
              args: ['tests/support/serve-web.mjs', '--port', '{port}'],
              log: '.e2e/logs/web.log',
            },
          },
    },
  ],
  credentials: {
    qa: {
      username: process.env.E2E_USER_QA_USERNAME || 'qa-placeholder@example.test',
      password: () => process.env.E2E_USER_QA_PASSWORD ?? '',
    },
  },
};
