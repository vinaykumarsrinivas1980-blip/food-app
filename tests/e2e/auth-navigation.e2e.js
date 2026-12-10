import { beforeEach, describe, test } from '@e2e-dev/web';
import { expect } from 'e2e';
import { enableFlutterSemantics } from '../support/flutter-web.mjs';

describe('authentication navigation', { tags: ['smoke', 'auth'] }, () => {
  beforeEach(async ({ app, browser }) => {
    await app.open('/');
    await enableFlutterSemantics(browser);
  });

  test('shows the welcome screen with guest preview option', async ({ browser, screen }) => {
    await expect(browser).toHaveTitle('ARTI Health');
    await expect(screen.getByText('Welcome Back!')).toBeVisible();
    await expect(screen.getByRole('button', 'Continue')).toBeVisible();
    await expect(screen.getByRole('button', 'Explore as Guest')).toBeVisible();
  });

  test('navigates to login from welcome', async ({ screen }) => {
    await screen.getByRole('button', 'Continue').tap();

    await expect(screen.getByText('Welcome back')).toBeVisible();
    await expect(screen.getByLabel('Email or mobile number')).toBeVisible();
    await expect(screen.getByLabel('Password')).toBeVisible();
    await expect(screen.getByRole('button', 'Sign in')).toBeVisible();
    await expect(screen.getByRole('button', 'Continue with Google')).toBeVisible();
    await expect(screen.getByRole('button', 'Continue with Facebook')).toBeVisible();
  });

  test('shows feedback when tapping Facebook social button', async ({ browser, screen }) => {
    await screen.getByRole('button', 'Continue').tap();
    await screen.getByRole('button', 'Continue with Facebook').waitFor();

    await screen.getByRole('button', 'Continue with Facebook').tap();

    await expect(
      browser.locator('flt-semantics-host').getByText(
        'Facebook sign-in is not configured yet. Please use Google, email, or Guest Preview.',
      ),
    ).toBeVisible();
  });

  test('validates empty login credentials', async ({ browser, screen }) => {
    await screen.getByRole('button', 'Continue').tap();
    await screen.getByLabel('Email or mobile number').waitFor();

    await screen.getByRole('button', 'Sign in').tap();

    const semantics = browser.locator('flt-semantics-host');
    await expect(semantics.getByText('Enter email or 10-digit number.')).toBeVisible();
    await expect(semantics.getByText('Enter your password.')).toBeVisible();
  });

  test('validates invalid login identifier format', async ({ browser, screen }) => {
    await screen.getByRole('button', 'Continue').tap();
    await screen.getByLabel('Email or mobile number').waitFor();

    await screen.getByLabel('Email or mobile number').pressSequentially('invalid-user');
    await screen.getByRole('button', 'Sign in').tap();

    await expect(
      browser.locator('flt-semantics-host').getByText('Enter a valid email or 10-digit number.'),
    ).toBeVisible();
  });

  test('navigates to sign up and opens personal data notice', async ({ screen }) => {
    await screen.getByRole('button', 'Continue').tap();
    await screen.getByRole('button', 'Sign up').waitFor();

    await screen.getByRole('button', 'Sign up').tap();
    await screen.getByText('processing of Personal data').tap();

    await expect(screen.getByText('Personal Data Processing')).toBeVisible();
  });

  test('navigates to forgot password from login', async ({ screen }) => {
    await screen.getByRole('button', 'Continue').tap();
    await screen.getByRole('button', 'Forgot password?').waitFor();

    await screen.getByRole('button', 'Forgot password?').tap();

    await expect(screen.getByText('Reset password')).toBeVisible();
    await expect(screen.getByRole('button', 'Send reset link')).toBeVisible();
  });
});
