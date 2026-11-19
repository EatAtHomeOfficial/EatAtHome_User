'use strict';

const fs = require('fs');
const path = require('path');

const COLOR = process.stdout.isTTY;
const paint = (code, s) => (COLOR ? `\u001b[${code}m${s}\u001b[0m` : s);

function stamp() {
  return new Date().toISOString().slice(11, 19);
}

function log(msg) {
  console.log(`${paint(90, stamp())} ${msg}`);
}

function step(msg) {
  console.log(`${paint(90, stamp())} ${paint(36, '>')} ${msg}`);
}

function ok(msg) {
  console.log(`${paint(90, stamp())} ${paint(32, '✔')} ${msg}`);
}

function warn(msg) {
  console.log(`${paint(90, stamp())} ${paint(33, '!')} ${msg}`);
}

function fail(msg) {
  console.error(`${paint(90, stamp())} ${paint(31, '✘')} ${msg}`);
}

/**
 * Persist the page state when an automated step cannot find what it expects.
 * This is the fastest way to repair a broken selector after LinkedIn ships a redesign.
 */
async function dumpDebug(page, reason) {
  const dir = path.resolve(__dirname, '..', 'debug');
  fs.mkdirSync(dir, { recursive: true });
  const ts = new Date().toISOString().replace(/[:.]/g, '-');
  const base = path.join(dir, `${reason}-${ts}`);
  try {
    await page.screenshot({ path: `${base}.png`, fullPage: true });
    fs.writeFileSync(`${base}.html`, await page.content());
    warn(`saved ${path.relative(process.cwd(), `${base}.png`)} and .html`);
  } catch (err) {
    warn(`could not save debug dump: ${err.message}`);
  }
  return base;
}

module.exports = { log, step, ok, warn, fail, dumpDebug };
