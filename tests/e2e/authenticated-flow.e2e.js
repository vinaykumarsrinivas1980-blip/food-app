import { describe, test } from '@e2e-dev/web';
import { expect } from 'e2e';
import { enableFlutterSemantics } from '../support/flutter-web.mjs';
import { loadLocalEnv } from '../support/load-env.mjs';

loadLocalEnv();

const qaUsername = process.env.E2E_USER_QA_USERNAME ?? '';
const qaPassword = process.env.E2E_USER_QA_PASSWORD ?? '';
const hasQaCreds =
  Boolean(qaUsername) &&
  Boolean(qaPassword) &&
  !qaUsername.includes('example.test');

describe('authenticated and guest dashboard flow', { tags: ['auth', 'qa'] }, () => {
  test('loads DashboardShell via QA credentials or guest exploration', async ({
    app,
    browser,
    screen,
  }) => {
    await browser.setViewport({ width: 390, height: 844 });
    await app.open('/');
    await enableFlutterSemantics(browser);

    if (!hasQaCreds) {
      await screen.getByRole('button', 'Explore as Guest').tap();
      const bandButton = screen.getByRole('button', 'Open Band Control Center');
      await expect(bandButton).toBeVisible({ timeout: 20_000 });
      await screen.getByRole('button', 'Activity').tap();
      await expect(screen.getByRole('heading', 'Activity & Workout')).toBeVisible();
      await screen.getByRole('button', 'Weight').tap();
      await expect(screen.getByRole('heading', 'Stats & Progress')).toBeVisible();
      return;
    }

    await screen.getByRole('button', 'Continue').tap();
    await screen.getByLabel('Email or mobile number').waitFor();

    await screen.getByLabel('Email or mobile number').pressSequentially(qaUsername);
    await screen.getByLabel('Password').pressSequentially(qaPassword);
    await screen.getByRole('button', 'Sign in').tap();

    const bandButton = screen.getByRole('button', 'Open Band Control Center');
    const profileHeading = screen.getByRole('heading', 'Set up your profile');
    const firebaseMissingNotice = browser
      .locator('flt-semantics-host')
      .getByText(/Firebase authentication is not configured in this environment/);
    await bandButton.or(profileHeading).or(firebaseMissingNotice).waitFor({ timeout: 20_000 });

    if (await firebaseMissingNotice.isVisible()) {
      await app.open('/');
      await enableFlutterSemantics(browser);
      await screen.getByRole('button', 'Explore as Guest').tap();
      await expect(bandButton).toBeVisible({ timeout: 20_000 });
      await screen.getByRole('button', 'Activity').tap();
      await expect(screen.getByRole('heading', 'Activity & Workout')).toBeVisible();
      await screen.getByRole('button', 'Weight').tap();
      await expect(screen.getByRole('heading', 'Stats & Progress')).toBeVisible();
      return;
    }

    if (await profileHeading.isVisible()) {
      for (const [label, value] of [
        ['Full name', 'QA Tester'],
        ['Age', '26'],
        ['Weight (kg)', '70'],
        ['Height (cm)', '175'],
      ]) {
        await screen.getByLabel(label).pressSequentially(value);
      }
      await screen.getByRole('button', 'Save profile').tap();
    }

    await expect(bandButton).toBeVisible({ timeout: 20_000 });
    await screen.getByRole('button', 'Activity').tap();
    await expect(screen.getByRole('heading', 'Activity & Workout')).toBeVisible();
    await screen.getByRole('button', 'Weight').tap();
    await expect(screen.getByRole('heading', 'Stats & Progress')).toBeVisible();
  });
});
