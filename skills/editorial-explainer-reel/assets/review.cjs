// Generic DOM/caption bounds auditor, dedicated cover renderer, and 24-frame contact sheet generator.
// Usage: node review.cjs [--cover ../../export/slug-cover.png]
// Optional env: CHROME_PATH=/path/to/chrome (auto-detected if omitted)

const fs = require('fs');
const path = require('path');
const url = require('url');
const pp = require('puppeteer-core');

function findChrome() {
  if (process.env.CHROME_PATH && fs.existsSync(process.env.CHROME_PATH)) {
    return process.env.CHROME_PATH;
  }
  const candidates = [
    '/usr/bin/google-chrome',
    '/usr/bin/chromium',
    '/usr/bin/chromium-browser',
    '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
    'C:/Program Files/Google/Chrome/Application/chrome.exe',
    'C:/Program Files (x86)/Google/Chrome/Application/chrome.exe',
  ];
  return candidates.find(c => fs.existsSync(c));
}

const args = process.argv.slice(2);
const coverIdx = args.indexOf('--cover');
const coverPath = coverIdx >= 0 ? args[coverIdx + 1] : 'cover.png';

const meta = JSON.parse(fs.readFileSync('assets/meta.json', 'utf8'));
const DUR = meta.duration.toFixed(2);
const compId = meta.composition_id || 'explainer_reel';

fs.writeFileSync(
  'index.html',
  fs.readFileSync('body.template', 'utf8')
    .replaceAll('__dur__', DUR)
    .replaceAll('__comp_id__', compId)
    .replaceAll('__title__', meta.title || compId)
    .replaceAll('__lang__', meta.lang || 'en')
    .replace('__shots__', fs.readFileSync('shots.json', 'utf8'))
    .replace('__cues__', fs.readFileSync('assets/cues.json', 'utf8').trim())
    .replace('__cap_html__', fs.readFileSync('assets/cap_html.json', 'utf8').trim())
);

(async () => {
  const executablePath = findChrome();
  if (!executablePath) {
    throw new Error('Chrome/Chromium not found. Set CHROME_PATH environment variable.');
  }
  const browser = await pp.launch({
    executablePath,
    headless: true,
    args: ['--disable-background-networking']
  });
  try {
    const p = await browser.newPage();
    p.on('pageerror', e => console.error('PAGEERROR:', e.message));
    await p.setViewport({ width: 1080, height: 1920, deviceScaleFactor: 1 });
    await p.goto(url.pathToFileURL(path.join(process.cwd(), 'index.html')).href);
    await p.evaluate(() => document.fonts.ready.then(() => true));

    const issues = await p.evaluate(() => {
      const found = new Set();
      for (const [a, b] of CAPTIONS) {
        for (const t of [(a + b) / 2, Math.max(a + 0.05, b - 0.04)]) {
          draw(t);
          if (!art.querySelector('g') && !art.querySelector('rect') && !art.querySelector('path')) {
            found.add('EMPTY@' + t.toFixed(2));
          }
          const cr = cap.getBoundingClientRect();
          if (cr.height > 205 || cap.scrollWidth > cap.clientWidth + 2 || cr.right > 968 || cr.left < 62 || cr.bottom > 1595) {
            found.add(`CAP_BOUNDS@${t.toFixed(2)}: ${cap.textContent.replace(/\n/g, ' / ')} (${Math.round(cr.left)}..${Math.round(cr.right)}, y=${Math.round(cr.top)}..${Math.round(cr.bottom)}, h=${Math.round(cr.height)})`);
          }
          for (const n of art.querySelectorAll('text')) {
            if (n.closest('[clip-path]')) continue;
            const r = n.getBoundingClientRect();
            if (r.width > 0 && (r.x < 50 || r.right > 995 || r.top < 150 || r.bottom > 1370)) {
              found.add(`BOUNDS@${t.toFixed(2)}: ${n.textContent} x=${Math.round(r.x)}..${Math.round(r.right)} y=${Math.round(r.top)}..${Math.round(r.bottom)}`);
            }
          }
        }
      }
      return [...found];
    });
    console.log('LOCAL_CHECK_ISSUES:', JSON.stringify(issues, null, 2));

    const hasCover = await p.evaluate(() => typeof cover === 'function');
    if (hasCover) {
      await p.evaluate(() => cover());
      await p.screenshot({ path: coverPath });
      console.log('Saved dedicated cover:', coverPath);
    }

    const total = Number(DUR);
    const sampleTimes = fs.existsSync('sample_times.json')
      ? JSON.parse(fs.readFileSync('sample_times.json', 'utf8'))
      : Array.from({ length: 24 }, (_, i) => +Math.min(total - 0.1, 0.8 + i * (total / 24)).toFixed(1));

    await p.setViewport({ width: 6480, height: 7680, deviceScaleFactor: 1 / 6 });
    await p.evaluate((times) => {
      cap.style.display = '';
      cap.hidden = false;
      const html = times.slice(0, 24).map((t, i) => {
        draw(t);
        return `<div style="position:absolute;width:1080px;height:1920px;overflow:hidden;left:${(i % 6) * 1080}px;top:${Math.floor(i / 6) * 1920}px">${art.outerHTML}${cap.outerHTML}</div>`;
      }).join('');
      document.body.style.cssText = document.documentElement.style.cssText = 'width:6480px;height:7680px';
      document.body.innerHTML = html;
    }, sampleTimes);
    await p.screenshot({ path: 'layout.jpg', quality: 85 });
    console.log('Saved 24-frame contact sheet: layout.jpg');
  } finally {
    await browser.close();
  }
})();
