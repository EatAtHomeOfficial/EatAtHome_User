'use strict';

const path = require('path');
const { chromium } = require('playwright-core');
const { step, ok, warn } = require('./log');

const FEED_URL = 'https://www.linkedin.com/feed/';
const LOGIN_URL = 'https://www.linkedin.com/login';

/**
 * Launch Chrome with a persistent profile so the LinkedIn session survives between
 * runs. The profile directory holds cookies only; passwords are never read or stored
 * by this tool - the one-time login is typed by the human into a real Chrome window.
 */
async function launch({ profileDir, headless = false, slowMo = 60 }) {
  const userDataDir = path.resolve(profileDir);
  step(`launching Chrome (profile: ${path.relative(process.cwd(), userDataDir)})`);
  const context = await chromium.launchPersistentContext(userDataDir, {
    channel: 'chrome',
    headless,
    slowMo,
    viewport: null,
    args: ['--start-maximized', '--no-first-run', '--no-default-browser-check'],
  });
  context.setDefaultTimeout(20000);
  context.setDefaultNavigationTimeout(60000);

  // New tab links inside LinkedIn should stay in the same window.
  context.on('page', (p) => p.setDefaultTimeout(20000));
  return context;
}

/**
 * Determine whether the profile is still authenticated.
 * `authwall` / `checkpoint` URLs also mean "not usable yet".
 */
async function sessionState(page) {
  const url = page.url();
  if (/\/checkpoint|\/authwall|\/uas\//.test(url)) return 'checkpoint';
  if (/\/login|\/signup/.test(url)) return 'logged-out';
  const loggedInMarker = page.locator(
    'header nav a[href*="/mynetwork"], .global-nav__me, [data-test-global-nav], a[href*="/feed/"]',
  );
  try {
    if ((await loggedInMarker.count()) > 0) return 'logged-in';
  } catch {
    // ignore
  }
  return 'unknown';
}

async function gotoFeed(page) {
  await page.goto(FEED_URL, { waitUntil: 'domcontentloaded' });
  // LinkedIn hydrates late; give the nav a moment to appear.
  await page.waitForTimeout(2500);
}

/**
 * Wait for the human to finish logging in / clearing a checkpoint.
 * Returns true once the feed is reachable.
 */
async function waitForManualLogin(page, { timeoutMs = 600000, pollMs = 2000 } = {}) {
  warn('not signed in yet - finish logging in inside the Chrome window.');
  warn(`waiting up to ${Math.round(timeoutMs / 60000)} minutes for the feed to load...`);
  const deadline = Date.now() + timeoutMs;
  let lastUrl = '';
  while (Date.now() < deadline) {
    await page.waitForTimeout(pollMs);
    if (page.isClosed()) return false;
    if (page.url() !== lastUrl) {
      lastUrl = page.url();
      step(`current page: ${lastUrl}`);
    }
    if (/\/feed/.test(page.url())) {
      const state = await sessionState(page);
      if (state === 'logged-in') {
        ok('signed in');
        return true;
      }
    }
  }
  return false;
}

async function ensureSignedIn(page, { loginTimeoutMs } = {}) {
  await gotoFeed(page);
  let state = await sessionState(page);

  if (state === 'logged-in') {
    ok('reusing saved LinkedIn session');
    return true;
  }

  if (state === 'logged-out' || state === 'unknown') {
    if (state !== 'logged-out') await page.goto(LOGIN_URL, { waitUntil: 'domcontentloaded' });
    const signedIn = await waitForManualLogin(page, { timeoutMs: loginTimeoutMs });
    if (!signedIn) return false;
    await gotoFeed(page);
    state = await sessionState(page);
  }

  if (state === 'checkpoint') {
    warn('LinkedIn is asking for a security checkpoint.');
    return waitForManualLogin(page, { timeoutMs: loginTimeoutMs });
  }

  return state === 'logged-in';
}

module.exports = { launch, ensureSignedIn, sessionState, gotoFeed, FEED_URL, LOGIN_URL };
