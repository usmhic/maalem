// Takes the web screenshots in docs/images/web from a running stack with demo data.
//
// Start the stack and load the demo data (see docs/development.md), set DEMO_PASSWORD to
// the password seed_demo printed, then, from the repository root, run Playwright's own
// image so nothing needs installing locally:
//
//   docker run --rm --network host -e DEMO_PASSWORD -v "$PWD:/work" -w /work/tools/screenshots \
//     mcr.microsoft.com/playwright:v1.66.0-noble \
//     sh -c 'npm install --no-save playwright@1.66.0 && node web.mjs'
//
// MAALEM_URL (default http://localhost:8080) and OUT (default ../../docs/images/web)
// change where it looks and writes.
import { mkdirSync } from 'node:fs';
import { chromium } from 'playwright';

const base = process.env.MAALEM_URL ?? 'http://localhost:8080';
const out = process.env.OUT ?? new URL('../../docs/images/web', import.meta.url).pathname;
const password = process.env.DEMO_PASSWORD; // The demo accounts' shared password.
if (!password) {
	console.error('Set DEMO_PASSWORD to the password that seed_demo printed.');
	process.exit(1);
}
const locales = { fr: 'fr-MA', ar: 'ar-MA', en: 'en-GB', es: 'es-ES' };
mkdirSync(out, { recursive: true });

const browser = await chromium.launch();

async function session(viewport, lang = 'fr', email) {
	const context = await browser.newContext({ viewport, deviceScaleFactor: 2, locale: locales[lang] });
	await context.addCookies([{ name: 'lang', value: lang, url: base }]);
	const page = await context.newPage();
	if (email) {
		await page.goto(`${base}/login`);
		await page.fill('input[name=email]', email);
		await page.fill('input[name=password]', password);
		await Promise.all([
			page.waitForURL((url) => !url.pathname.startsWith('/login')),
			page.press('input[name=password]', 'Enter')
		]);
	}
	return page;
}

async function shot(page, path, name, fullPage = false) {
	await page.goto(base + path, { waitUntil: 'networkidle' });
	await page.screenshot({ path: `${out}/${name}.png`, fullPage });
	console.log('saved', name);
}

const desktop = { width: 1280, height: 800 };
const phone = { width: 390, height: 844 };
const customer = 'amina@demo.maalem.ma';
const pro = 'youssef.plombier@demo.maalem.ma';
const staff = 'admin@demo.maalem.ma';

let page = await session(desktop);
await shot(page, '/', '01-home');
await shot(page, '/pros', '02-search');
await shot(page, '/pros/youssef-plomberie', '03-provider');
page = await session(phone);
await shot(page, '/', '04-home-phone');
page = await session(desktop, 'fr', customer);
await shot(page, '/bookings', '05-bookings');
const booking = await page.locator('a[href^="/bookings/MLM-"]').first().getAttribute('href');
await shot(page, booking, '06-booking');
page = await session(desktop, 'fr', pro);
await shot(page, '/pro', '07-pro-dashboard');
await shot(page, '/pro/availability', '08-pro-availability');
page = await session(desktop, 'ar');
await shot(page, '/', '09-home-ar');
page = await session(phone, 'fr', pro);
await shot(page, '/pro', '10-pro-dashboard-phone', true);
page = await session(desktop, 'ar', pro);
await shot(page, '/pro', '11-pro-dashboard-ar');
page = await session(desktop, 'en');
await shot(page, '/', '12-home-en');
await shot(page, '/pros?city=marrakech', '13-search-city-en');
page = await session(desktop, 'es');
await shot(page, '/pros/youssef-plomberie', '14-provider-es');
await page.locator('details.lang summary').click();
await page.screenshot({ path: `${out}/15-language-menu-es.png` });
console.log('saved', '15-language-menu-es');
page = await session(desktop, 'en', staff);
await shot(page, '/staff', '16-staff-en');
await shot(page, '/staff/bookings', '17-staff-bookings-en');
await browser.close();
