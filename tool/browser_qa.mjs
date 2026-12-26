import assert from 'node:assert/strict';
import {mkdir} from 'node:fs/promises';
import {resolve} from 'node:path';
import {pathToFileURL} from 'node:url';

// Use an existing Puppeteer installation and Chrome. Neither ships in the app.
const {default: puppeteer} = await import(process.env.PUPPETEER_ENTRY
  ? pathToFileURL(resolve(process.env.PUPPETEER_ENTRY)).href : 'puppeteer-core');
const base = process.env.STRIDE_URL || 'http://127.0.0.1:8432';
const stage = process.argv[2];
assert.ok(['before', 'after'].includes(stage), 'Specify before or after');
const directory = resolve('verification', stage);
await mkdir(directory, {recursive: true});
const browser = await puppeteer.launch({
  executablePath: process.env.CHROME_PATH, headless: true,
  args: ['--no-first-run', '--enable-unsafe-swiftshader'],
});
try {
  const page = await browser.newPage();
  const errors = [];
  page.on('pageerror', error => errors.push(error.message));
  for (const [name, width, height] of [
    ['desktop', 1440, 900], ...(stage === 'after' ? [['ultrawide', 2560, 1080], ['laptop', 1280, 720], ['small-phone', 320, 568]] : []),
    ['tablet', 768, 1024], ['mobile', 390, 844],
  ]) {
    await page.setViewport({width, height, deviceScaleFactor: 1, hasTouch: ['tablet','mobile','small-phone'].includes(name)});
    await page.goto(base, {waitUntil: 'domcontentloaded'});
    await page.waitForFunction(() => performance.getEntriesByName('storefront-first-frame').length > 0);
    await page.waitForSelector('::-p-aria(Next featured shoe)');
    await new Promise(done => setTimeout(done, 1700));
    await page.screenshot({path: resolve(directory, name + '.png')});
    assert.ok(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth));
    console.log(name + ' captured');
  }
  if (stage === 'after') {
    const session = await page.createCDPSession();
    async function readTree() {
      const {nodes} = await session.send('Accessibility.getFullAXTree');
      return nodes.filter(node => !node.ignored && node.name?.value);
    }
    async function find(name, actionable = false) {
      let nodes;
      const end = Date.now() + 7000;
      do {
        nodes = await readTree();
        const match = nodes.find(node => {
          const label = node.name.value;
          return actionable
            ? node.backendDOMNodeId && ['button','radio','checkbox','switch','option','link','menuitem'].includes(node.role.value)
              && (label === name || label === name + ' ' + name)
            : label.includes(name);
        });
        if (match) return match;
        await new Promise(done => setTimeout(done, 100));
      } while (Date.now() < end);
      throw Error('Missing ' + name + ' at ' + page.url() + '\n' +
        nodes.map(node => node.role.value + ' ' + node.name.value).join(' | '));
    }
    const wait = name => find(name);
    const activate = async name => {
      const {backendDOMNodeId} = await find(name, true);
      const {model} = await session.send('DOM.getBoxModel', {backendNodeId: backendDOMNodeId});
      const [left, top, , , right, bottom] = model.border;
      const x = (left + right) / 2, y = (top + bottom) / 2;
      if (page.viewport().hasTouch) {
        await page.touchscreen.tap(x, y);
      } else {
        await page.mouse.click(x, y);
        await page.mouse.move(1, 1);
      }
      await new Promise(done => setTimeout(done, 400));
    };
    const navigate = async route => {
      await page.goto(base + '/#' + route, {waitUntil: 'domcontentloaded'});
      await page.reload({waitUntil: 'domcontentloaded'});
      await page.waitForFunction(() => performance.getEntriesByName('storefront-first-frame').length > 0);
    };
    await activate('Open menu');
    await activate('Running');
    await wait('RUNNING.');
    await page.screenshot({path: resolve(directory, 'catalog-mobile.png')});
    console.log('Touch-width drawer opened the running collection');
    await page.setViewport({width: 1440, height: 900});
    await navigate('/');
    await activate('Next featured shoe');
    await activate('View Nike Air Max');
    await wait('Zoom product image');
    await activate('Zoom product image');
    await activate('Reset image zoom');
    await activate('40');
    await activate('Save pair');
    await wait('Remove from saved');
    await page.screenshot({path: resolve(directory, 'details.png')});
    await activate('Add to bag');
    await activate('View bag');
    await activate('Increase quantity');
    await wait('Shopping bag (2)');
    await page.screenshot({path: resolve(directory, 'bag.png')});
    await activate('Review checkout');
    await wait('Online payment unavailable');
    await wait('$358.40');
    await page.screenshot({path: resolve(directory, 'checkout.png')});
    await page.reload({waitUntil: 'domcontentloaded'});
    await wait('Shopping bag (2)');
    await wait('$358.40');
    await activate('Saved pairs');
    await wait('Unsave Nike Air Max');
    await page.screenshot({path: resolve(directory, 'saved.png')});
    console.log('Featured shoe, zoom, size, favourites, quantity, checkout and reload passed');
    await activate('Shopping bag (2)');
    await activate('Decrease quantity');
    await wait('Shopping bag (1)');
    await activate('Remove Nike Air Max');
    await activate('Keep pair');
    await activate('Remove Nike Air Max');
    await activate('Remove');
    await wait('Your bag is empty.');
    console.log('Quantity decrease, cancel removal and confirmed removal passed');
    await activate('Search shoes');
    await page.keyboard.type('Jordan');
    await wait('1 pair');
    await activate('Filters');
    await activate('43');
    await activate('Apply filters');
    await wait('No pairs found.');
    await activate('Clear filters');
    await wait('8 pairs');
    console.log('Keyboard search, combined filters and reset passed');
    await activate('Profile');
    await wait('YOUR PROFILE.');
    await page.screenshot({path: resolve(directory, 'profile.png')});
    await activate('Order history');
    await wait('No orders yet.');
    console.log('Profile navigation and empty order history passed');
    await navigate('/');
    let reachedCollection = false;
    for (let i = 0; i < 24; i++) {
      await page.keyboard.press('Tab');
      await new Promise(done => setTimeout(done, 50));
      const nodes = await readTree();
      reachedCollection = nodes.some(node => node.name.value === 'Shop the collection' &&
        node.properties?.some(prop => prop.name === 'focused' && prop.value.value));
      if (reachedCollection) break;
    }
    assert.ok(reachedCollection, 'Keyboard traversal reaches the collection action');
    await page.keyboard.press('Enter');
    await wait('ALL SHOES.');
    console.log('Tab traversal and Enter activation passed');
    await page.setViewport({width: 844, height: 390, hasTouch: true});
    await navigate('/');
    await activate('Open menu');
    await activate('Basketball');
    await wait('BASKETBALL.');
    assert.ok(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth));
    console.log('Landscape navigation passed');

    await page.setViewport({width: 1280, height: 720, hasTouch: false});
    for (const reduced of [false, true]) {
      await page.emulateMediaFeatures([{name: 'prefers-reduced-motion', value: reduced ? 'reduce' : 'no-preference'}]);
      await page.mouse.move(0, 0);
      await navigate('/');
      await wait('View Nike Jordan');
      await new Promise(done => setTimeout(done, 1700));
      const hero = await find('View Nike Jordan', true);
      const {model} = await session.send('DOM.getBoxModel', {backendNodeId: hero.backendDOMNodeId});
      const [left, top, , , right, bottom] = model.border;
      const clip = {x: Math.round((left + right) / 2 - 80), y: Math.round((top + bottom) / 2 - 60), width: 160, height: 120};
      const resting = await page.screenshot({clip});
      await page.mouse.move(right - 14, top + 12);
      await new Promise(done => setTimeout(done, 350));
      const hovered = await page.screenshot({clip});
      assert.equal(Buffer.from(resting).equals(Buffer.from(hovered)), reduced,
        'Laptop parallax follows the browser motion preference');
      // Sample the browser frame clock during the forward transition.
      const cadence = reduced ? null : page.evaluate(() => new Promise(done => {
        const gaps = [];
        const start = performance.now();
        let previous;
        function sample(now) {
          if (previous !== undefined) gaps.push(now - previous);
          previous = now;
          if (now - start < 800) return requestAnimationFrame(sample);
          gaps.sort((a, b) => a - b);
          done({samples: gaps.length, medianMs: gaps[Math.floor(gaps.length / 2)],
            p95Ms: gaps[Math.floor(gaps.length * .95)], over50Ms: gaps.filter(ms => ms > 50).length});
        }
        requestAnimationFrame(sample);
      }));
      await activate('View Nike Jordan');
      await wait('Zoom product image');
      if (cadence) console.log('Chrome frame intervals during product navigation', await cadence);
      await activate('Back');
      await wait('Next featured shoe');
    }
    console.log('Laptop parallax, reduced-motion stillness and forward/back navigation passed');
  }
  assert.deepEqual(errors, []);
} finally {
  await browser.close();
}
