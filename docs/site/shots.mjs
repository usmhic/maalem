// The scenes for screenshots.mjs. The phones show the mobile app instead: see README.md.
// Start the app with its demo data first:
//   docker compose up --build -d && docker compose run --rm api python manage.py seed_demo
const base = process.env.APP_URL ?? 'http://localhost:8080';
const pro = 'youssef.plombier@demo.maalem.ma';
const password = process.env.DEMO_PASSWORD ?? 'maalem-demo';

export default {
  base,
  ids: async () => ({}),
  cookies: (lang) => [{ name: 'lang', value: lang, url: base }],
  async signIn(page, email) {
    await page.goto('/login');
    await page.fill('input[name=email]', email);
    await page.fill('input[name=password]', password);
    await page.press('input[name=password]', 'Enter');
    await page.waitForURL((url) => !url.pathname.startsWith('/login'));
  },
  shots: [
    { name: 'home', device: 'desktop', path: () => '/' },
    { name: 'search', device: 'desktop', path: () => '/pros' },
    { name: 'dashboard', device: 'desktop', as: pro, path: () => '/pro' },
    { name: 'admin', device: 'desktop', as: 'admin@demo.maalem.ma', path: () => '/staff' },
  ],
};
