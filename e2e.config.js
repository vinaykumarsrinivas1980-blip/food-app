import { web } from '@e2e-dev/web';
import { loadLocalEnv } from './tests/support/load-env.mjs';

loadLocalEnv();

const externalUrl = process.env.APP_URL;

const qaUsername = process.env.E2E_USER_QA_USERNAME;
const qaPassword = process.env.E2E_USER_QA_PASSWORD;

/** @type {import('e2e').E2EConfig} */
export default {
  tests: 'tests/e2e/**/*.e2e.js',
  timeout: 120_000,
  actionTimeout: 30_000,
  assertionTimeout: process.env.CI ? 25_000 : 5_000,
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
  ...(qaUsername && qaPassword && qaPassword.length >= 6
    ? {
        credentials: {
          qa: {
            username: qaUsername,
            password: qaPassword,
          },
        },
      }
    : {}),
};
