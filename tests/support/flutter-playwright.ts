import { expect, type Locator, type Page } from '@playwright/test';

/**
 * Focuses a Flutter Web semantic `<input>` and types text reliably, retrying if
 * Flutter's DomTextEditingStrategy resets the input during initial focus setup.
 */
export async function typeFlutterField(
  page: Page,
  field: Locator,
  value: string,
): Promise<void> {
  await expect(async () => {
    await field.click();
    await expect(field).toBeFocused();
    await page.waitForTimeout(80);
    await field.press('Control+A');
    await field.press('Backspace');
    await field.pressSequentially(value, { delay: 15 });
    await expect(field).toHaveValue(value);
  }).toPass({ timeout: 10_000 });
}
