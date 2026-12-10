import { expect, test } from '@playwright/test';
import { enableFlutterSemantics } from '../support/flutter-web.mjs';
import { typeFlutterField } from '../support/flutter-playwright';
import { loadLocalEnv } from '../support/load-env.mjs';

loadLocalEnv();

const qaEmail = process.env.TEST_USER_EMAIL ?? '';
const qaPassword = process.env.TEST_USER_PASSWORD ?? '';

test.describe('Authenticated & Guest Dashboard Flow', () => {
  test('verifies sign-in flow when QA credentials are provided, or guest fallback otherwise', async ({
    page,
  }) => {
    await page.setViewportSize({ width: 390, height: 844 });
    await page.goto('/');
    await enableFlutterSemantics(page);

    if (!qaEmail || !qaPassword) {
      await page.getByRole('button', { name: 'Continue' }).click();
      await expect(page.getByText('Welcome back')).toBeVisible();
      await page.getByRole('button', { name: 'Explore as Guest' }).or(
        page.getByRole('button', { name: 'Sign in' }),
      ).first().waitFor();
      await page.goto('/');
      await enableFlutterSemantics(page);
      await page.getByRole('button', { name: 'Explore as Guest' }).click();
      await expect(
        page.getByRole('button', { name: 'Open Band Control Center' }),
      ).toBeVisible();
      return;
    }

    await page.getByRole('button', { name: 'Continue' }).click();

    const emailField = page.getByLabel('Email or mobile number');
    await typeFlutterField(page, emailField, qaEmail);

    const passwordField = page.getByLabel('Password');
    await typeFlutterField(page, passwordField, qaPassword);

    await page.getByRole('button', { name: 'Sign in' }).click();

    const bandButton = page.getByRole('button', { name: 'Open Band Control Center' });
    const profileHeading = page.getByRole('heading', { name: 'Set up your profile' });
    const firebaseMissingNotice = page
      .locator('flt-semantics-host')
      .getByText(/Firebase authentication is not configured in this environment/);
    await expect(bandButton.or(profileHeading).or(firebaseMissingNotice)).toBeVisible({
      timeout: 20_000,
    });

    if (await firebaseMissingNotice.isVisible()) {
      await page.goto('/');
      await enableFlutterSemantics(page);
      await page.getByRole('button', { name: 'Explore as Guest' }).click();
      await expect(bandButton).toBeVisible({ timeout: 20_000 });
      return;
    }

    if (await profileHeading.isVisible()) {
      for (const [label, value] of [
        ['Full name', 'QA Tester'],
        ['Age', '26'],
        ['Weight (kg)', '70'],
        ['Height (cm)', '175'],
      ]) {
        const field = page.getByLabel(label);
        await typeFlutterField(page, field, value);
      }
      await page.getByRole('button', { name: 'Save profile' }).click();
    }

    await expect(bandButton).toBeVisible({ timeout: 20_000 });

    await page.getByRole('button', { name: 'Activity' }).click();
    await expect(page.getByRole('heading', { name: 'Activity & Workout' })).toBeVisible();

    await page.getByRole('button', { name: 'Weight' }).click();
    await expect(page.getByRole('heading', { name: 'Stats & Progress' })).toBeVisible();

    await page.getByRole('button', { name: 'Calz Coach' }).click();
    await expect(page.getByRole('heading', { name: 'AI Meal Nutrition Scanner' })).toBeVisible();

    await page.getByRole('button', { name: 'Wellness' }).click();
    await expect(page.getByRole('heading', { name: 'Wellness & Hydration' })).toBeVisible();
  });
});
