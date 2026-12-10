import { expect, test } from '@playwright/test';
import { enableFlutterSemantics } from '../support/flutter-web.mjs';
import { typeFlutterField } from '../support/flutter-playwright';

test.describe('Guest Preview & Post-Login Dashboard', () => {
  test.beforeEach(async ({ page }) => {
    await page.setViewportSize({ width: 390, height: 844 });
    await page.goto('/');
    await enableFlutterSemantics(page);
    await page.getByRole('button', { name: 'Explore as Guest' }).click();
    await expect(page.getByText('ESP32 Wrist Band')).toBeVisible();
  });

  test('navigates across all five dashboard tabs without errors', async ({ page }) => {
    const errors: string[] = [];
    page.on('pageerror', (err) => errors.push(err.message));

    await page.getByRole('button', { name: 'Activity' }).click();
    await expect(page.getByRole('heading', { name: 'Activity & Workout' })).toBeVisible();
    await expect(
      page.getByRole('group', { name: /30-Day Activity Calendar/ }),
    ).toBeVisible();

    await page.getByRole('button', { name: 'Calz Coach' }).click();
    await expect(page.getByRole('heading', { name: 'AI Meal Nutrition Scanner' })).toBeVisible();

    await page.getByRole('button', { name: 'Weight' }).click();
    await expect(page.getByRole('heading', { name: 'Stats & Progress' })).toBeVisible();
    await expect(page.getByRole('group', { name: /Weight progress/ })).toBeVisible();

    await page.getByRole('button', { name: 'Wellness' }).click();
    await expect(page.getByRole('heading', { name: 'Wellness & Hydration' })).toBeVisible();
    await expect(
      page.getByRole('group', { name: /Nutrition Analytics \(30 Days\)/ }),
    ).toBeVisible();

    await page.getByRole('button', { name: 'Home' }).click();
    await expect(
      page.getByRole('button', { name: 'Open Band Control Center' }),
    ).toBeVisible();
    expect(errors).toEqual([]);
  });

  test('logs water intake on Wellness tab', async ({ page }) => {
    await page.getByRole('button', { name: 'Wellness' }).click();
    await expect(page.getByRole('group', { name: /0\.0 \/ 2\.5 L/ })).toBeVisible();

    await page.getByRole('button', { name: '+500ml' }).click();

    await expect(page.getByRole('group', { name: /0\.5 \/ 2\.5 L/ })).toBeVisible();
    await expect(page.getByRole('group', { name: /20% of daily goal/ })).toBeVisible();
  });

  test('calculates and logs meal nutrition via text & gram input', async ({ page }) => {
    await page.getByRole('button', { name: 'Calz Coach' }).click();
    await expect(page.getByText('Or Add Meal in Text Format')).toBeVisible();

    const foodField = page.getByLabel('What did you eat?');
    await typeFlutterField(page, foodField, '2 Rotis and Paneer');

    const gramsField = page.getByLabel('Weight in Grams');
    await typeFlutterField(page, gramsField, '250');

    await page.getByRole('button', { name: 'Calculate' }).click();

    const logButton = page.getByRole('button', { name: 'Log Meal to Daily Food Log' });
    await expect(logButton).toBeVisible({ timeout: 25_000 });
    await logButton.click();

    await expect(page.getByText(/1 saved/)).toBeVisible();
  });

  test('opens ESP32 Health Band screen and toggles Demo Simulator', async ({ page }) => {
    await page.getByRole('button', { name: 'Open Band Control Center' }).click();
    await expect(page.getByRole('heading', { name: 'ESP32 Health Band' })).toBeVisible();
    await expect(page.getByText('Disconnected', { exact: true })).toBeVisible();

    await page.getByRole('button', { name: 'Demo Sim' }).click();

    await expect(page.getByText('Simulator', { exact: true })).toBeVisible();
    await expect(page.getByRole('button', { name: 'Stop Sim' })).toBeVisible();
  });
});
