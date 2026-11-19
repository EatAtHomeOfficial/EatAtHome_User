'use strict';

const fs = require('fs');
const { step, ok, warn } = require('./log');
const S = require('./selectors');

/**
 * Open the "Start a post" composer.
 * LinkedIn sometimes opens it as a modal, sometimes as a feed route - both end up
 * with a [role="dialog"] and a Quill editor, which is what we wait for.
 */
async function openComposer(page) {
  step('opening the post composer');
  const trigger = await S.findFirst(page, S.COMPOSER_TRIGGERS, { timeout: 25000 });
  if (!trigger) throw new Error('could not find the "Start a post" button');

  await trigger.locator.click();
  const editor = await S.findFirst(page, S.EDITORS, { timeout: 25000 });
  if (!editor) throw new Error('composer opened but no editable text box appeared');
  ok('composer is open');
  return editor.locator;
}

/**
 * Insert the post body line by line.
 *
 * `keyboard.insertText` is used instead of `type` on purpose: it does not emit
 * keydown events, so the #hashtag / @mention autocomplete cannot steal our
 * Enter presses. Shift+Enter is a soft break inside Quill and keeps the caret
 * in the same block, which is what a human pasting from an editor gets.
 */
async function typeBody(page, text, { typingDelay = 0, editor } = {}) {
  step(`writing ${text.length} characters`);
  await editor.click();

  const lines = text.replace(/\r\n/g, '\n').split('\n');
  for (let i = 0; i < lines.length; i += 1) {
    if (lines[i].length > 0) {
      if (typingDelay > 0) await page.keyboard.type(lines[i], { delay: typingDelay });
      else await page.keyboard.insertText(lines[i]);
    }
    if (i < lines.length - 1) await page.keyboard.press('Shift+Enter');
  }

  // Verify the editor actually received the text before moving on.
  const written = (await editor.innerText().catch(() => '')) || '';
  if (written.trim().length < text.trim().length * 0.5) {
    warn('editor looks empty after typing - falling back to fill()');
    await editor.fill(text);
  }
  ok('text inserted');
}

/**
 * Attach images. Prefers setting the hidden file input directly; falls back to
 * clicking "Add a photo" and answering the file chooser.
 */
async function attachImages(page, imagePaths, { uploadTimeoutMs = 180000 } = {}) {
  if (imagePaths.length === 0) return;

  step(`attaching ${imagePaths.length} image(s)`);
  let handled = false;

  const input = await S.findFirst(page, S.FILE_INPUTS, { timeout: 5000, requireVisible: false });
  if (input) {
    try {
      await input.locator.setInputFiles(imagePaths);
      handled = true;
      ok('files handed to the file input');
    } catch (err) {
      warn(`direct file input failed: ${err.message}`);
    }
  }

  if (!handled) {
    const trigger = await S.findFirst(page, S.ADD_MEDIA, { timeout: 10000 });
    if (!trigger) throw new Error('no file input and no "Add a photo" button found');
    const chooserPromise = page.waitForEvent('filechooser', { timeout: 10000 });
    await trigger.locator.click();
    const chooser = await chooserPromise;
    await chooser.setFiles(imagePaths);
    ok('files handed to the file chooser');
  }

  step('waiting for uploads to finish');
  const next = await S.findFirst(page, S.NEXT_BUTTON, {
    timeout: uploadTimeoutMs,
    requireEnabled: true,
  });

  if (next) {
    await next.locator.click();
    ok('advanced past the media editor');
    return;
  }

  const done = await S.findFirst(page, S.DONE_BUTTON, {
    timeout: 5000,
    requireEnabled: true,
  });
  if (done) {
    await done.locator.click();
    ok('media editor closed');
    return;
  }

  warn('no Next/Done button became enabled; continuing anyway');
}

/**
 * Click the primary "Post" button. Scoped to the dialog and matched exactly so we
 * never hit "Repost" or a feed post's own button.
 */
async function submit(page) {
  step('clicking Post');
  const primary = await S.findFirst(page, S.POST_BUTTON, { timeout: 15000, requireEnabled: true });
  if (primary) {
    await primary.locator.click();
    return true;
  }

  // Fallback: exact-match role lookup, then pick the last visible+enabled match.
  const matches = page.getByRole('button', { name: 'Post', exact: true });
  for (let i = (await matches.count()) - 1; i >= 0; i -= 1) {
    const candidate = matches.nth(i);
    if ((await candidate.isVisible()) && (await candidate.isEnabled())) {
      await candidate.click();
      return true;
    }
  }

  throw new Error('could not find an enabled Post button');
}

/** Wait for LinkedIn's success toast, or for the composer to disappear. */
async function waitForPublished(page, { timeoutMs = 60000 } = {}) {
  const toast = await S.findFirst(page, S.SUCCESS_TOAST, { timeout: timeoutMs });
  if (toast) return 'toast';

  const deadline = Date.now() + 15000;
  while (Date.now() < deadline) {
    if (await S.isGone(page, S.MODAL)) return 'modal-closed';
    await page.waitForTimeout(500);
  }
  return 'unknown';
}

/** Validate and normalise the image list before touching the browser. */
function validateImages(paths, { max = 20 } = {}) {
  const allowed = new Set(['.jpg', '.jpeg', '.png', '.gif']);
  const out = [];
  for (const p of paths) {
    const abs = require('path').resolve(p);
    if (!fs.existsSync(abs)) throw new Error(`image not found: ${p}`);
    const ext = require('path').extname(abs).toLowerCase();
    if (!allowed.has(ext)) throw new Error(`unsupported image type: ${ext} (${p})`);
    out.push(abs);
  }
  if (out.length > max) throw new Error(`LinkedIn accepts at most ${max} images per post`);
  return out;
}

module.exports = {
  openComposer,
  typeBody,
  attachImages,
  submit,
  waitForPublished,
  validateImages,
};
