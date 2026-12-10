import { beforeEach, describe, test } from '@e2e-dev/web';
import { expect } from 'e2e';
import { enableFlutterSemantics } from '../support/flutter-web.mjs';

describe('guest dashboard and core flows', { tags: ['smoke', 'dashboard'] }, () => {
  beforeEach(async ({ app, browser }) => {
    await browser.setViewport({ width: 390, height: 844 });
    await app.open('/');
    await enableFlutterSemantics(browser);
    await browser.locator('flt-semantics-host').getByRole('button', 'Explore as Guest').tap();
    await browser.locator('flt-semantics-host').getByText('ESP32 Wrist Band').waitFor();
  });

  test('navigates across all five dashboard tabs', async ({ screen }) => {
    await screen.getByRole('button', 'Activity').tap();
    await expect(screen.getByRole('heading', 'Activity & Workout')).toBeVisible();

    await screen.getByRole('button', 'Calz Coach').tap();
    await expect(screen.getByRole('heading', 'AI Meal Nutrition Scanner')).toBeVisible();

    await screen.getByRole('button', 'Weight').tap();
    await expect(screen.getByRole('heading', 'Stats & Progress')).toBeVisible();

    await screen.getByRole('button', 'Wellness').tap();
    await expect(screen.getByRole('heading', 'Wellness & Hydration')).toBeVisible();

    await screen.getByRole('button', 'Home').tap();
    await expect(screen.getByRole('button', 'Open Band Control Center')).toBeVisible();
  });

  test('tracks water intake on Wellness tab', async ({ screen }) => {
    await screen.getByRole('button', 'Wellness').tap();
    await screen.getByRole('button', '+500ml').waitFor();

    await screen.getByRole('button', '+500ml').tap();

    await expect(screen.getByRole('group', /0\.5 \/ 2\.5 L/)).toBeVisible();
  });

  test('toggles Demo Simulator on Health Band Control Center', async ({ screen }) => {
    await screen.getByRole('button', 'Open Band Control Center').tap();
    await screen.getByRole('button', 'Demo Sim').waitFor();

    await screen.getByRole('button', 'Demo Sim').tap();

    await expect(screen.getByText('Simulator')).toBeVisible();
    await expect(screen.getByRole('button', 'Stop Sim')).toBeVisible();
  });
});
