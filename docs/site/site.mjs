// What is particular to this project. Texts are in content/, colours in theme.css.
export default {
  repo: 'usmhic/maalem',
  license: 'AGPL-3.0-or-later',
  defaultLang: 'fr',
  themeColor: '#ffc533',
  logo: {
    main: 'brand/logo.svg',
    dark: 'brand/logo-dark.svg',
    ar: 'brand/logo-ar.svg',
    arDark: 'brand/logo-ar-dark.svg',
    icon: 'brand/icon.svg',
  },
  fonts: [
    '@fontsource/zilla-slab/700.css',
    '@fontsource-variable/changa/index.css',
    '@fontsource-variable/ibm-plex-sans/index.css',
    '@fontsource/ibm-plex-sans-arabic/arabic-400.css',
    '@fontsource/ibm-plex-sans-arabic/arabic-600.css',
    '@fontsource/ibm-plex-sans-arabic/arabic-700.css',
  ],
  openapi: 'openapi/openapi.json',
  // Guides: [page name, Markdown file]. Titles and summaries are in content/, under docs.
  docs: [
    {
      id: 'learn',
      pages: [
        ['tutorial', 'docs/tutorial/README.md'],
        ['tutorial-1', 'docs/tutorial/01-run-it.md'],
        ['tutorial-2', 'docs/tutorial/02-follow-a-booking.md'],
        ['tutorial-3', 'docs/tutorial/03-your-first-change.md'],
        ['tutorial-4', 'docs/tutorial/04-where-next.md'],
      ],
    },
    {
      id: 'architecture',
      pages: [
        ['architecture', 'docs/architecture.md'],
        ['design', 'docs/brand.md'],
        ['scaling', 'docs/scaling.md'],
      ],
    },
    {
      id: 'build',
      pages: [
        ['development', 'docs/development.md'],
        ['mobile', 'apps/mobile/README.md'],
        ['configuration', 'docs/configuration.md'],
        ['deployment', 'docs/deployment.md'],
        ['administration', 'docs/administration.md'],
      ],
    },
    { id: 'reference', pages: [['api', 'docs/api.md']] },
    { id: 'examples', pages: [['example-book-a-pro', 'examples/book-a-pro/README.md']] },
    {
      id: 'contribute',
      pages: [
        ['contributing', 'CONTRIBUTING.md'],
        ['code-of-conduct', 'CODE_OF_CONDUCT.md'],
        ['security', 'SECURITY.md'],
        ['changelog', 'CHANGELOG.md'],
      ],
    },
  ],
  // Who to write to about the project.
  contact: 'https://oussama.hichou.me/#contact',
  // The amounts of the invoice, in dirhams, in the order of content/, under model.
  invoice: [250, 12.5, 25, 37.5],
  // Where the figures in content/, under market, were published.
  market: [
    [
      'Maroc.ma / HCP',
      'https://www.maroc.ma/fr/actualites/le-secteur-informel-compte-environ-203-millions-dunites-de-production',
    ],
    [
      'Le Matin / HCP',
      'https://lematin.ma/economie/informel-au-maroc-2-millions-dunites-lintegration-tarde/282262',
    ],
    [
      'le360 / ANRT',
      'https://fr.le360.ma/economie/un-quart-des-marocains-achetent-desormais-en-ligne-en-hausse-de-65-en-cinq-ans_NJBP7FBCGJF4TCG4MKYEVOJMU4/',
    ],
  ],
  // The walkthrough's screenshots, by name in shots/<language>/.
  steps: ['phone-home', 'phone-search', 'phone-pro', 'phone-booking', 'phone-dashboard'],
  // What each side has: a web page and, when they have one, their version of the app.
  sides: [{ page: 'dashboard', app: 'phone-dashboard' }, { page: 'admin' }],
  // The system, left to right.
  nodes: [
    { id: 'browser', column: 0, name: 'Browser' },
    { id: 'mobile', column: 0, name: 'Flutter app' },
    { id: 'web', column: 1, name: 'SvelteKit' },
    { id: 'api', column: 1, name: 'Django API' },
    { id: 'worker', column: 1, name: 'Worker' },
    { id: 'scheduler', column: 1, name: 'Scheduler' },
    { id: 'db', column: 2, name: 'PostgreSQL 19' },
    { id: 'redis', column: 2, name: 'Redis', optional: true },
    { id: 'cmi', column: 2, name: 'CMI', optional: true },
    { id: 'files', column: 2, name: 'Disk / S3', optional: true },
  ],
  stack: [
    [['Python 3.14', 'Django 6.1', 'Django Ninja', 'Gunicorn'], 'api'],
    [['PostgreSQL 19', 'django-tasks-db', 'Redis'], 'db'],
    [['SvelteKit 3', 'Svelte 5'], 'web'],
    [['Flutter 3.50', 'Material 3', 'Cupertino'], 'mobile'],
    [['pytest', 'Vitest', 'flutter test', 'Maestro'], 'tests'],
    [['Docker', 'Caddy', 'GitHub Actions', 'GHCR'], 'ops'],
  ],
  sample: {
    request: 'curl "http://localhost:8080/api/v1/providers?category=plomberie&limit=1"',
    response: `{
  "items": [
    {
      "slug": "youssef-plomberie",
      "display_name": "Youssef Plomberie",
      "city": { "slug": "tanger", "name": "Tanger", "country": "MA" },
      "rating_avg": 5.0,
      "completed_jobs": 1,
      "years_experience": 12,
      "is_verified": true,
      "consultation_price": 5000,
      "starting_price": 25000
      // ...
    }
  ],
  "count": 1
}`,
  },
  contributeCommands: [
    'git clone https://github.com/usmhic/maalem.git\ncd maalem\nmake install',
    'make up && make seed    # http://localhost:8080',
    'make lint typecheck test',
    'git switch -c feat/my-idea\ngit commit -m "feat(web): my idea"',
  ],
  wayLinks: [
    '{docs}/tutorial-3/',
    '{github}/tree/main/apps/web/src/lib/i18n',
    '{github}/issues',
    '{docs}/security/',
  ],
};
