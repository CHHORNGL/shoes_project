import assert from 'node:assert/strict';
import {resolve} from 'node:path';
import {pathToFileURL} from 'node:url';

const {webkit, devices} = await import(process.env.PLAYWRIGHT_ENTRY
  ? pathToFileURL(resolve(process.env.PLAYWRIGHT_ENTRY)).href : 'playwright-core');
const browser = await webkit.launch();
try {
  const context = await browser.newContext({...devices['iPhone 13'], reducedMotion: 'reduce'});
  const page = await context.newPage();
  const errors = [];
  page.on('pageerror', error => errors.push(error.message));
  const button = name => page.getByRole('button', {name, exact: true}).first();
  await page.goto(process.env.STRIDE_URL || 'http://127.0.0.1:8432', {waitUntil: 'domcontentloaded'});
  await page.waitForFunction(() => performance.getEntriesByName('storefront-first-frame').length > 0);
  await button('Open menu').tap();
  await button('Running').tap();
  await page.waitForURL('**/shop/Running');
  await button(/^View Nike Pegasus Premium\b/).tap();
  await page.waitForURL('**/product/Nike%20Pegasus%20Premium');
  assert.ok(await button('Select a size to add').isDisabled());
  await page.getByRole('checkbox', {name:'40', exact:true}).tap();
  await button('Save pair').tap();
  await button('Add to bag').tap();
  await button('Shopping bag (1)').tap();
  await button('Review checkout').tap();
  await page.waitForURL('**/checkout');
  await page.reload({waitUntil:'domcontentloaded'});
  await button('Shopping bag (1)').waitFor();
  assert.ok(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth));
  assert.deepEqual(errors, []);
  console.log('WebKit', browser.version(), 'passed touch navigation, size selection, bag and checkout reload');
} finally {
  await browser.close();
}
