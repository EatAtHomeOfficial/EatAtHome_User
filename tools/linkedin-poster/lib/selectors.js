'use strict';

/**
 * LinkedIn's DOM is obfuscated and changes without notice, so every step keeps a
 * list of candidate selectors ordered most-specific first. When one breaks, add a
 * new candidate here instead of editing the flow.
 */

const COMPOSER_TRIGGERS = [
  '[role="dialog"] button:has-text("Start a post")',
  'button.share-box-feed-entry__trigger',
  'button:has-text("Start a post")',
  '[aria-label*="Start a post" i]',
  '[aria-label*="Create a post" i]',
  'div[role="button"]:has-text("Start a post")',
];

const EDITORS = [
  '[role="dialog"] .ql-editor[contenteditable="true"]',
  '.share-creation-state .ql-editor[contenteditable="true"]',
  '.ql-editor[contenteditable="true"]',
  '[role="dialog"] [contenteditable="true"][role="textbox"]',
  '[contenteditable="true"][role="textbox"]',
];

const FILE_INPUTS = [
  '[role="dialog"] input[type="file"][accept*="image"]',
  'input[type="file"][accept*="image"]',
  '[role="dialog"] input[type="file"]',
  'input[type="file"]',
];

const ADD_MEDIA = [
  '[role="dialog"] button[aria-label*="Add a photo" i]',
  'button[aria-label*="Add a photo" i]',
  '[role="dialog"] button:has-text("Add a photo")',
  'button:has-text("Add a photo")',
  '[role="dialog"] [aria-label*="Add media" i]',
];

const NEXT_BUTTON = [
  '[role="dialog"] button[aria-label="Next"]',
  '[role="dialog"] button:has-text("Next")',
  'button[aria-label="Next"]',
];

const DONE_BUTTON = [
  '[role="dialog"] button[aria-label="Done"]',
  '[role="dialog"] button:has-text("Done")',
];

const POST_BUTTON = [
  '.share-actions__primary-action',
  '[role="dialog"] button[aria-label="Post"]',
];

const SUCCESS_TOAST = [
  '.artdeco-toast-item--success',
  '[role="status"]:has-text("Post successful")',
];

const MODAL = ['[role="dialog"]'];

/**
 * Resolve the first candidate selector that currently matches a usable element.
 * Returns null instead of throwing so callers can decide on a fallback.
 */
async function findFirst(
  page,
  selectors,
  { timeout = 15000, requireVisible = true, requireEnabled = false, poll = 250 } = {},
) {
  const deadline = Date.now() + timeout;
  for (;;) {
    for (const selector of selectors) {
      const locator = page.locator(selector).first();
      try {
        if ((await locator.count()) === 0) continue;
        if (requireVisible && !(await locator.isVisible())) continue;
        if (requireEnabled && !(await locator.isEnabled())) continue;
        return { locator, selector };
      } catch {
        // Element detached mid-check; try the next candidate.
      }
    }
    if (Date.now() >= deadline) return null;
    await page.waitForTimeout(poll);
  }
}

/** True when no candidate matches any more (used to detect the composer closing). */
async function isGone(page, selectors) {
  for (const selector of selectors) {
    const locator = page.locator(selector).first();
    try {
      if ((await locator.count()) > 0 && (await locator.isVisible())) return false;
    } catch {
      // ignore
    }
  }
  return true;
}

module.exports = {
  COMPOSER_TRIGGERS,
  EDITORS,
  FILE_INPUTS,
  ADD_MEDIA,
  NEXT_BUTTON,
  DONE_BUTTON,
  POST_BUTTON,
  SUCCESS_TOAST,
  MODAL,
  findFirst,
  isGone,
};
