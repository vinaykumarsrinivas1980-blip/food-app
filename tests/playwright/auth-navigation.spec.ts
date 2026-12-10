import { expect, test } from '@playwright/test';
import { enableFlutterSemantics } from '../support/flutter-web.mjs';

test.describe('Authentication & Navigation', () => {
  test('renders welcome screen without runtime or font errors', async ({ page }) => {
    const errors: string[] = [];
    const fontWarnings: string[] = [];
    page.on('pageerror', (err) => errors.push(err.message));
    page.on('console', (msg) => {
      if (msg.type() === 'error') {
        errors.push(msg.text());
      }
      if (msg.text().includes('Failed to load font')) {
        fontWarnings.push(msg.text());
      }
    });

    await page.goto('/');
    await enableFlutterSemantics(page);

    await expect(page).toHaveTitle('ARTI Health');
    await expect(page.getByText('Welcome Back!')).toBeVisible();
    await expect(
      page.getByText('Enter personal details to keep your health journey on track.'),
    ).toBeVisible();
    await expect(page.getByRole('button', { name: 'Continue' })).toBeVisible();
    await expect(page.getByRole('button', { name: 'Explore as Guest' })).toBeVisible();
    expect(errors).toEqual([]);
    expect(fontWarnings).toEqual([]);
  });

  test('navigates from welcome to login screen and centers desktop form', async ({ page }) => {
    await page.setViewportSize({ width: 1280, height: 720 });
    await page.goto('/');
    await enableFlutterSemantics(page);

    await page.getByRole('button', { name: 'Continue' }).click();

    await expect(page.getByText('Welcome back')).toBeVisible();
    await expect(page.getByLabel('Email or mobile number')).toBeVisible();
    await expect(page.getByLabel('Password')).toBeVisible();
    const signInButton = page.getByRole('button', { name: 'Sign in' });
    await expect(signInButton).toBeVisible();
    const box = await signInButton.boundingBox();
    expect(box).not.toBeNull();
    expect(box!.width).toBeLessThanOrEqual(460);

    await expect(page.getByRole('button', { name: 'Continue with Google' })).toBeVisible();
    await expect(page.getByRole('button', { name: 'Continue with Facebook' })).toBeVisible();
  });

  test('shows clear feedback when tapping unconfigured Facebook sign-in', async ({ page }) => {
    await page.goto('/');
    await enableFlutterSemantics(page);
    await page.getByRole('button', { name: 'Continue' }).click();

    await page.getByRole('button', { name: 'Continue with Facebook' }).click();

    await expect(
      page.locator('flt-semantics-host').getByText(
        'Facebook sign-in is not configured yet. Please use Google, email, or Guest Preview.',
      ),
    ).toBeVisible();
  });

  test('validates empty and malformed login inputs', async ({ page }) => {
    await page.goto('/');
    await enableFlutterSemantics(page);
    await page.getByRole('button', { name: 'Continue' }).click();

    await page.getByRole('button', { name: 'Sign in' }).click();
    const semantics = page.locator('flt-semantics-host');
    await expect(
      semantics.getByText('Enter email or 10-digit number.'),
    ).toBeVisible();
    await expect(
      semantics.getByText('Enter your password.'),
    ).toBeVisible();

    const identifierField = page.getByLabel('Email or mobile number');
    await identifierField.click();
    await identifierField.pressSequentially('invalid-user');
    await page.getByRole('button', { name: 'Sign in' }).click();
    await expect(
      semantics.getByText('Enter a valid email or 10-digit number.'),
    ).toBeVisible();
  });

  test('navigates to sign up, checks password rules, privacy dialog, and checkbox enforcement', async ({ page }) => {
    await page.goto('/');
    await enableFlutterSemantics(page);
    await page.getByRole('button', { name: 'Continue' }).click();
    await page.getByRole('button', { name: 'Sign up' }).click();

    await expect(page.getByText('Get Started')).toBeVisible();
    await expect(page.getByLabel('Full name')).toBeVisible();

    // Privacy dialog opens on tap
    await page.getByText('processing of Personal data').click();
    await expect(page.getByText('Personal Data Processing')).toBeVisible();
    await page.getByRole('button', { name: 'Close' }).click();

    // Password validation rules
    const emailField = page.getByLabel('Email');
    await emailField.click();
    await emailField.pressSequentially('test@example.com');
    const passwordField = page.getByLabel('Password', { exact: true });
    await passwordField.click();
    await passwordField.pressSequentially('123');
    const confirmField = page.getByLabel('Confirm password');
    await confirmField.click();
    await confirmField.pressSequentially('456');
    await page.getByRole('button', { name: 'Sign up' }).click();

    const semantics = page.locator('flt-semantics-host');
    await expect(semantics.getByText('Use at least 6 characters.')).toBeVisible();
    await expect(semantics.getByText('Passwords do not match.')).toBeVisible();

    // Unchecked privacy box blocks signup
    await passwordField.click();
    await passwordField.press('Control+A');
    await passwordField.pressSequentially('secret123');
    await confirmField.click();
    await confirmField.press('Control+A');
    await confirmField.pressSequentially('secret123');
    const privacyCheckbox = page.getByRole('checkbox');
    await privacyCheckbox.click();
    await expect(privacyCheckbox).not.toBeChecked();
    await page.getByRole('button', { name: 'Sign up' }).click();

    await expect(
      semantics.getByText('Please agree to the processing of Personal data to continue.'),
    ).toBeVisible();
  });

  test('navigates to forgot password and validates email', async ({ page }) => {
    await page.goto('/');
    await enableFlutterSemantics(page);
    await page.getByRole('button', { name: 'Continue' }).click();

    await page.getByRole('button', { name: 'Forgot password?' }).click();

    await expect(page.getByText('Reset password')).toBeVisible();
    await expect(page.getByText('Forgot your password?')).toBeVisible();
    await page.getByRole('button', { name: 'Send reset link' }).click();
    await expect(
      page.locator('flt-semantics-host').getByText('Enter your email.'),
    ).toBeVisible();
  });
});
