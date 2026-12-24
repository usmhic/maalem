// The scenes for screenshots.mjs. Start the app with its demo data first:
//   docker compose up --build -d && docker compose run --rm api python manage.py seed_demo
const base = process.env.APP_URL ?? 'http://localhost:8080';
const api = process.env.API_URL ?? base;
const customer = 'amina@demo.maalem.ma';
const pro = 'youssef.plombier@demo.maalem.ma';
const password = 'maalem-demo';

export default {
  base,
  async ids() {
    const call = async (path, options) => (await fetch(`${api}/api/v1${path}`, options)).json();
    const session = await call('/auth/login', {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({ email: customer, password }),
    });
    const token = session.access_token;
    const bookings = await call('/bookings', { headers: { authorization: `Bearer ${token}` } });
    const list = bookings.items ?? bookings.results ?? bookings;
    return { booking: (list.find((b) => b.status === 'awaiting_payment') ?? list[0]).reference };
  },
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
    { name: 'phone-home', device: 'phone', path: () => '/' },
    {
      name: 'phone-search',
      device: 'phone',
      path: () => '/pros?category=plomberie',
      before: (page) => page.mouse.wheel(0, 430).then(() => page.waitForTimeout(300)),
    },
    { name: 'phone-pro', device: 'phone', path: () => '/pros/youssef-plomberie' },
    {
      name: 'phone-booking',
      device: 'phone',
      as: customer,
      path: (ids) => `/bookings/${ids.booking}`,
    },
    { name: 'phone-dashboard', device: 'phone', as: pro, path: () => '/pro' },
  ],
};
