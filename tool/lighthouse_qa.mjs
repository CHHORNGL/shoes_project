import {writeFile} from 'node:fs/promises';
import {resolve} from 'node:path';
import {pathToFileURL} from 'node:url';

const base = process.env.STRIDE_URL || 'http://127.0.0.1:8432';
const {default: puppeteer} = await import(process.env.PUPPETEER_ENTRY
  ? pathToFileURL(resolve(process.env.PUPPETEER_ENTRY)).href : 'puppeteer-core');
const {navigation, desktopConfig, generateReport} = await import(process.env.LIGHTHOUSE_ENTRY
  ? pathToFileURL(resolve(process.env.LIGHTHOUSE_ENTRY)).href : 'lighthouse');

for (const profile of ['mobile', 'desktop']) {
  const browser = await puppeteer.launch({executablePath: process.env.CHROME_PATH,
    headless: true, args: ['--no-first-run', '--enable-unsafe-swiftshader']});
  try {
    const page = await browser.newPage();
    const preset = profile === 'desktop' ? desktopConfig : {extends: 'lighthouse:default'};
    const config = {...preset, settings: {...preset.settings, blankPage: base + '/version.json'}};
    const {lhr} = await navigation(page, base, {config});
    if (lhr.runtimeError) throw Error(lhr.runtimeError.message);
    await writeFile(resolve('verification', 'lighthouse-' + profile + '.html'), generateReport(lhr));
    console.log(profile, Object.fromEntries(Object.entries(lhr.categories)
      .map(([name, value]) => [name, Math.round(value.score * 100)])));
    for (const id of ['speed-index', 'total-blocking-time', 'cumulative-layout-shift']) {
      console.log(id, lhr.audits[id].displayValue);
    }
  } finally {
    await browser.close();
  }
}
