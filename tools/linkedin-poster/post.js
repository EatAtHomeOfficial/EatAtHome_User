#!/usr/bin/env node
'use strict';

/**
 * Human-assisted LinkedIn posting.
 *
 * What it does: opens Chrome with a persistent profile, opens the post composer,
 * writes the text, attaches images, and - by default - stops there so you can review
 * and press "Post" yourself. Pass --auto-post to let it click the button.
 *
 * Why human-in-the-loop by default: automated activity violates LinkedIn's User
 * Agreement (section on bots/scraping) and can get the account restricted. Keeping a
 * real person to review each post is both safer and better content.
 */

const fs = require('fs');
const path = require('path');
const { launch, ensureSignedIn, sessionState, gotoFeed, LOGIN_URL } = require('./lib/browser');
const composer = require('./lib/composer');
const S = require('./lib/selectors');
const { log, step, ok, warn, fail, dumpDebug } = require('./lib/log');

const ROOT = __dirname;

const DEFAULTS = {
  text: null,
  textFile: null,
  images: [],
  dir: path.join(ROOT, 'content'),
  autoPost: false,
  dryRun: false,
  loginOnly: false,
  checkOnly: false,
  headless: false,
  loginTimeoutMin: 10,
  reviewTimeoutMin: 15,
  typingDelay: 0,
  slowMo: 60,
  profile: path.join(ROOT, '.auth', 'profile'),
  clearProfile: false,
};

function usage() {
  console.log(`
Usage: node post.js [options]

Content
  --text "<body>"          post body (overrides the file)
  --text-file <path>       read the body from a file
  --image <path>           attach an image (repeatable)
  --images <a.jpg,b.jpg>   attach several images at once
  --dir <path>             content folder (default: ./content)
                           reads <dir>/post.txt and every image in <dir>/images/

Flow
  --check                  report whether the saved session is still signed in, then exit
  --login                  only open Chrome so you can sign in, then exit
  --dry-run                print the resolved post and images, launch nothing
  --auto-post              click "Post" instead of leaving it for you to review
  --review-timeout <min>   how long to wait for you to press Post (default: 15)
  --login-timeout <min>    how long to wait for a manual sign-in (default: 10)

Browser
  --profile <path>         Chrome profile directory (default: ./.auth/profile)
  --clear-profile          delete the saved session before launching
  --headless               run without a window (not recommended: you cannot review)
  --slow-mo <ms>           delay between Playwright actions (default: 60)
  --typing-delay <ms>      delay per typed character (default: 0 = paste-like)
  -h, --help               show this help
`);
}

function parseArgs(argv) {
  const opts = { ...DEFAULTS };
  const take = (i, flag) => {
    const v = argv[i + 1];
    if (v === undefined || v.startsWith('--')) throw new Error(`${flag} needs a value`);
    return v;
  };

  for (let i = 0; i < argv.length; i += 1) {
    const arg = argv[i];
    switch (arg) {
      case '--text': opts.text = take(i, arg); i += 1; break;
      case '--text-file': opts.textFile = take(i, arg); i += 1; break;
      case '--image': opts.images.push(take(i, arg)); i += 1; break;
      case '--images':
        opts.images.push(...take(i, arg).split(',').map((s) => s.trim()).filter(Boolean));
        i += 1;
        break;
      case '--dir': opts.dir = take(i, arg); i += 1; break;
      case '--review-timeout': opts.reviewTimeoutMin = Number(take(i, arg)); i += 1; break;
      case '--login-timeout': opts.loginTimeoutMin = Number(take(i, arg)); i += 1; break;
      case '--typing-delay': opts.typingDelay = Number(take(i, arg)); i += 1; break;
      case '--slow-mo': opts.slowMo = Number(take(i, arg)); i += 1; break;
      case '--profile': opts.profile = take(i, arg); i += 1; break;
      case '--auto-post': opts.autoPost = true; break;
      case '--dry-run': opts.dryRun = true; break;
      case '--login': opts.loginOnly = true; break;
      case '--check': opts.checkOnly = true; break;
      case '--clear-profile': opts.clearProfile = true; break;
      case '--headless': opts.headless = true; break;
      case '-h':
      case '--help': usage(); process.exit(0);
      default: throw new Error(`unknown option: ${arg}`);
    }
  }
  return opts;
}

function resolveContent(opts) {
  let text = opts.text;
  if (!text && opts.textFile) text = fs.readFileSync(path.resolve(opts.textFile), 'utf8');
  if (!text) {
    const fallback = path.join(opts.dir, 'post.txt');
    if (!fs.existsSync(fallback)) {
      throw new Error(`no post text: pass --text, --text-file, or create ${fallback}`);
    }
    step(`reading ${path.relative(process.cwd(), fallback)}`);
    text = fs.readFileSync(fallback, 'utf8');
  }
  text = text.replace(/\r\n/g, '\n').trim();

  let images = [...opts.images];
  if (images.length === 0) {
    const dir = path.join(opts.dir, 'images');
    if (fs.existsSync(dir)) {
      images = fs
        .readdirSync(dir)
        .filter((f) => /\.(jpe?g|png|gif)$/i.test(f))
        .sort()
        .map((f) => path.join(dir, f));
    }
  }

  return { text, images };
}

function preview(text, images) {
  const width = 72;
  console.log(`\n${'─'.repeat(width)}`);
  console.log(`Post preview (${text.length}/3000 characters, ${images.length} image(s))`);
  console.log('─'.repeat(width));
  console.log(text.length > 900 ? `${text.slice(0, 900)}\n… [truncated]` : text);
  if (images.length) {
    console.log('─'.repeat(width));
    for (const img of images) console.log(`  + ${path.basename(img)}`);
  }
  console.log(`${'─'.repeat(width)}\n`);
}

async function withBrowser(opts, fn) {
  const context = await launch({ profileDir: opts.profile, headless: opts.headless, slowMo: opts.slowMo });
  const page = context.pages()[0] || (await context.newPage());
  const close = () => context.close().catch(() => {});
  process.once('SIGINT', async () => {
    warn('interrupted');
    await close();
    process.exit(130);
  });
  try {
    return await fn(page, context);
  } finally {
    await close();
  }
}

async function run() {
  const opts = parseArgs(process.argv.slice(2));

  if (opts.clearProfile) {
    const dir = path.resolve(opts.profile);
    fs.rmSync(dir, { recursive: true, force: true });
    warn(`cleared saved session at ${dir}`);
  }

  if (opts.checkOnly) {
    return withBrowser(opts, async (page) => {
      await gotoFeed(page);
      const state = await sessionState(page);
      console.log('');
      if (state === 'logged-in') ok('saved LinkedIn session is still valid');
      else {
        warn(`session state: ${state}`);
        warn('run "npm run login" to sign in');
      }
      return state === 'logged-in' ? 0 : 1;
    });
  }

  if (opts.loginOnly) {
    return withBrowser(opts, async (page) => {
      await page.goto(LOGIN_URL, { waitUntil: 'domcontentloaded' });
      const signedIn = await ensureSignedIn(page, {
        loginTimeoutMs: opts.loginTimeoutMin * 60_000,
      });
      if (signedIn) ok('login saved - future runs will reuse this session');
      else fail('timed out waiting for sign-in');
      return signedIn ? 0 : 1;
    });
  }

  const { text, images } = resolveContent(opts);
  if (!text) throw new Error('post text is empty');
  if (text.length > 3000) throw new Error(`post is ${text.length} characters; LinkedIn allows 3000`);
  const imagePaths = composer.validateImages(images);
  preview(text, imagePaths);
  if (opts.dryRun) {
    ok('dry run - nothing was launched');
    return 0;
  }

  return withBrowser(opts, async (page) => {
    const signedIn = await ensureSignedIn(page, {
      loginTimeoutMs: opts.loginTimeoutMin * 60_000,
    });
    if (!signedIn) {
      await dumpDebug(page, 'login-failed');
      fail('not signed in - aborting');
      return 1;
    }

    await gotoFeed(page);

    let editor;
    try {
      editor = await composer.openComposer(page);
      await composer.typeBody(page, text, { editor, typingDelay: opts.typingDelay });
      await composer.attachImages(page, imagePaths);
    } catch (err) {
      await dumpDebug(page, 'compose-failed');
      fail(`could not prepare the post: ${err.message}`);
      warn('screenshot + DOM saved under debug/ - fix the selector and rerun');
      return 1;
    }

    if (opts.autoPost) {
      try {
        await composer.submit(page);
      } catch (err) {
        await dumpDebug(page, 'submit-failed');
        fail(`could not click Post: ${err.message}`);
        return 1;
      }
      const result = await composer.waitForPublished(page);
      if (result === 'toast' || result === 'modal-closed') {
        ok('post published');
        return 0;
      }
      fail('clicked Post but no confirmation appeared - check the browser window');
      return 1;
    }

    console.log('');
    ok('post is composed and waiting for you');
    log('Review it in the Chrome window, then click "Post" yourself.');
    log(`Will wait up to ${opts.reviewTimeoutMin} minutes for the post to go out.`);

    const deadline = Date.now() + opts.reviewTimeoutMin * 60_000;
    while (Date.now() < deadline) {
      const toast = await page
        .locator('.artdeco-toast-item--success, [role="status"]:has-text("Post successful")')
        .first()
        .count()
        .catch(() => 0);
      if (toast > 0) {
        ok('post published');
        return 0;
      }
      if (await S.isGone(page, S.MODAL)) {
        log('composer closed');
        return 0;
      }
      if (page.isClosed()) {
        warn('browser window closed before the post was confirmed');
        return 1;
      }
      await page.waitForTimeout(1500);
    }

    warn('review timed out - nothing was posted; the browser will be closed');
    return 1;
  });
}

run()
  .then((code) => process.exit(code ?? 0))
  .catch((err) => {
    fail(err.message);
    if (process.env.DEBUG) console.error(err);
    process.exit(1);
  });
