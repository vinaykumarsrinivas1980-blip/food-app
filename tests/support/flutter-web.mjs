/**
 * @typedef {{
 *   locator(selector: string): {
 *     waitFor(options?: { state?: 'attached' | 'detached' | 'visible' | 'hidden'; timeout?: number }): Promise<void>;
 *   };
 *   evaluate<T>(fn: () => T): Promise<T>;
 * }} SemanticsTarget
 */

/**
 * Activates Flutter Web's semantics tree so accessibility role/label queries resolve.
 * @param {SemanticsTarget} target
 */
export async function enableFlutterSemantics(target) {
  await target.locator('flt-semantics-placeholder').waitFor({ state: 'attached' });
  await target.evaluate(() => {
    const placeholder = document.querySelector('flt-semantics-placeholder');
    if (placeholder instanceof HTMLElement) {
      placeholder.click();
    }
  });
  await target.locator('flt-semantics-host').waitFor({ state: 'attached' });
}
