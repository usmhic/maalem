// The technical pages, in English only.
export default {
  next: {
    tech: 'How it’s built',
    contribute: 'Take part',
    docs: 'Read the guides',
    ai: 'Start with an AI assistant',
    tutorial: 'Follow the tutorial',
  },
  tech: {
    title: 'Built like good joinery',
    lead: 'One Django API, one PostgreSQL database, and clients for the web, Android and iOS. Every piece fits through one checked contract.',
    facts: [
      ['{endpoints}', 'API operations, all in the contract'],
      ['3', 'clients on one API: web, Android, iOS'],
      ['85%', 'minimum test coverage of the API'],
      ['4', 'languages, checked by tests'],
    ],
    flow: {
      title: 'Follow a request',
      text: 'Pick a scenario and watch which part of the system does the work.',
      nodes: {
        browser: 'HTML and forms',
        mobile: 'Android and iOS',
        web: 'Renders pages, keeps the session',
        api: 'Owns data and rules',
        worker: 'Emails and push',
        scheduler: 'Deadlines and earnings',
        db: 'Data and task queue',
        redis: 'Cache and rate limits',
        cmi: 'Card payments',
        files: 'Photos',
      },
      flows: [
        {
          name: 'Request a booking',
          steps: [
            ['browser', 'The customer sends the form. It works without JavaScript.'],
            ['web', 'SvelteKit adds the token from an httpOnly cookie and calls the API.'],
            [
              'api',
              'The API locks the professional’s row, so two people can’t take the same slot.',
            ],
            ['db', 'The booking, its price and its first event are saved together.'],
            ['worker', 'The professional gets a notification in their own language.'],
          ],
        },
        {
          name: 'Pay for it',
          steps: [
            ['mobile', 'The app opens the checkout page in a browser window.'],
            ['cmi', 'The customer pays on CMI’s own page. No card number reaches Maalem.'],
            [
              'api',
              'CMI calls back with a signed result. Only this confirms the booking, never the browser.',
            ],
            [
              'db',
              'The payment keeps a copy of the fees used, and the professional’s share is held.',
            ],
          ],
        },
        {
          name: 'Release the earnings',
          steps: [
            ['scheduler', 'It looks for finished jobs whose dispute window is over.'],
            ['db', 'Held earnings become available, once.'],
            ['worker', 'The professional is told that the money is ready.'],
            ['api', 'They ask for a payout, and staff mark it as paid.'],
          ],
        },
      ],
    },
    decisions: {
      title: 'Decisions, with their price',
      items: [
        [
          'One API for every client',
          'The web, Android and iOS follow the same rules because there is only one place that knows them. CI fails if the contract drifts from the code.',
          'A change in the API means regenerating the types.',
        ],
        [
          'PostgreSQL holds the queue',
          'Tasks live next to the data, so a booking and its notification are saved or lost together, with no broker to run.',
          'Very high volumes would need a dedicated queue.',
        ],
        [
          'Tokens stay out of the browser',
          'The web server keeps them in httpOnly cookies, out of reach of any script on the page.',
          'Every page needs a running Node server.',
        ],
        [
          'Only the bank confirms a payment',
          'A return to the site proves nothing. The signed callback does.',
          'The server must be reachable from the internet to take cards.',
        ],
        [
          'Fees are data',
          'A policy per city, trade and kind of booking, edited in the admin. Each payment keeps a copy, so past ones never change.',
          'Staff must take care when they edit them.',
        ],
        [
          'One state machine for bookings',
          'Every change of status goes through one function that checks it and writes it to the history.',
          'A new status touches the API and every client.',
        ],
        [
          'One app, two versions',
          'Customers and professionals each get their own tabs and pages. Your account decides which, so nobody wades through the other side.',
          'Every change has to be tried from both sides.',
        ],
        [
          'The admin panel is on the web only',
          'Work that touches everyone deserves a wide screen, and the phone app stays small. The API checks every change and writes down who made it.',
          'Staff away from a desk use the browser of their phone.',
        ],
        [
          'A suspension counts at once',
          'The API looks the account up on each request, so a token that is still valid opens nothing once its owner is suspended.',
          'One more short query per request.',
        ],
      ],
    },
    stack: {
      title: 'The stack',
      parts: {
        api: [
          'API',
          'Typed endpoints that validate and check permissions, over services that hold the rules.',
        ],
        db: [
          'Data',
          'PostgreSQL keeps the data and the tasks. Redis is a cache you can leave out.',
        ],
        web: [
          'Web app',
          'Server-rendered pages and form actions, with types generated from the contract.',
        ],
        mobile: [
          'Mobile app',
          'One codebase that looks at home on iPhone, iPad and Android, with the same paths as the web.',
        ],
        tests: [
          'Tests',
          'Against a real PostgreSQL for the API, and through every screen of the mobile app, on simulators too.',
        ],
        ops: [
          'Delivery',
          'One Compose file with HTTPS through Caddy, and images published on each merge.',
        ],
      },
    },
    integrations: {
      title: 'What it connects to',
      items: [
        [
          'CMI',
          'Card payments through Moroccan banks. A sandbox replaces them in development, and production refuses it.',
        ],
        [
          'Your push service',
          'Phones are registered and messages are ready. Plug in Firebase, APNs or UnifiedPush with one class; until then, notifications stay in the app.',
        ],
        ['S3-compatible storage', 'Photos on disk by default, or in a bucket behind a CDN.'],
        ['SMTP', 'Emails through any provider, set with one URL.'],
        ['Sentry or GlitchTip', 'Error reports without user details, cookies or request bodies.'],
        [
          'Your app',
          'The API is public and documented. The example books a plumber in a few lines.',
        ],
      ],
    },
    app: {
      title: 'Inside the mobile app',
      text: 'Pages at the top, the API at the bottom. A folder may only use the ones below it, and a test checks every import.',
      layers: [
        ['routing', 'The web app’s addresses, and the tabs of each version'],
        ['ui', 'Screens, and the widgets they share'],
        ['state', 'Session and language'],
        ['l10n', 'Texts, shared with the web app'],
        ['api', 'Requests, their address, the stored sign-in'],
      ],
      items: [
        [
          'HTTPS, or nothing',
          'With any other address the app stops at once. Only a developer’s own computer may do without.',
        ],
        [
          'The sign-in stays put',
          'The Keychain or the Android Keystore encrypts it, for this phone only. It is in no backup.',
        ],
        [
          'No endless wait',
          'A request gives up after 20 seconds, a minute for photos. A lost signal signs nobody out.',
        ],
        [
          'Sizes under test',
          'One column on a phone, two on its side, tabs at the side on a wide tablet. A test opens every screen on each size, in French and Arabic.',
        ],
        [
          'The brand, by day and night',
          'One set of colours for the whole app. A test checks that text stays readable on each, and the icon has light, dark and tinted versions.',
        ],
        [
          'Walked through, not only compiled',
          'Maestro finds a plumber and books, then works as the professional, on an Android emulator and an iPhone simulator, then opens a small phone and an iPad, both ways up.',
        ],
      ],
    },
    api: {
      title: 'An API you can read',
      text: 'JSON over HTTP, stable error codes, times with their zone and money in centimes. Searching for a professional needs no account.',
    },
    quality: {
      title: 'What keeps it honest',
      items: [
        [
          'Passwords and sessions',
          'Argon2 hashes, 15-minute access tokens, and refresh tokens you can revoke.',
        ],
        ['Exact money', 'Amounts are whole centimes. Floating point is never used for a price.'],
        ['Tests on the real thing', 'API tests use PostgreSQL, not a mock.'],
        ['Screens under test', 'The mobile tests drive the real screens.'],
        ['Readable by everyone', 'Text contrast meets WCAG AA, and layouts flip for Arabic.'],
        [
          'A contract that can’t drift',
          'CI exports the schema and the clients’ types again and compares them.',
        ],
      ],
    },
    scale: {
      title: 'Grows when you need it',
      text: 'The same images go from one small server to several cities. Each stage says when to move on.',
      items: [
        ['One server', 'Docker Compose, for up to a few thousand bookings a day.'],
        [
          'Two or more',
          'A managed database, S3 for photos and identical app servers behind a balancer.',
        ],
        [
          'Several cities',
          'Read replicas, a CDN and separate workers, when measurements ask for them.',
        ],
      ],
    },
  },
  contribute: {
    title: 'Bring your tools',
    lead: 'Fix a sentence, add a trade, build a feature. The tutorial takes you through the whole project in an afternoon.',
    stepsTitle: 'Your first change',
    steps: [
      [
        'Get the code',
        'You need Python 3.14 with uv, Node.js 26 with pnpm, and Flutter only for the mobile app.',
      ],
      [
        'Start the platform',
        'The whole stack with demo data. The development guide also runs each app on its own.',
      ],
      ['Run the checks', 'The same ones as CI: linters, types and tests.'],
      [
        'Open a pull request',
        'Work on a branch and use Conventional Commits. CI also builds the images and the apps.',
      ],
    ],
    waysTitle: 'Ways to help',
    ways: [
      ['Write a feature', 'Chapter 3 of the tutorial adds one, from the API to the page.'],
      [
        'Improve a translation',
        'Each language is one file. A test tells you if something is missing.',
      ],
      ['Report a problem', 'Say what you did, what you expected and what happened.'],
      ['Report a vulnerability', 'Privately, please. The security policy says how.'],
    ],
  },
  ai: {
    title: 'Start with an AI assistant',
    lead: 'The repository tells your assistant how it works. Open it in Claude Code, Copilot, Cursor or any tool that reads AGENTS.md, and ask.',
    stepsTitle: 'From clone to pull request',
    steps: [
      [
        'Open the project',
        'Your assistant reads AGENTS.md first: the commands, where each part lives, the rules on money and what it must never do. Claude Code is shown here; any other tool opens the same folder.',
        'git clone https://github.com/usmhic/maalem.git\ncd maalem\nclaude',
        'sh',
      ],
      [
        'Ask for a tour',
        'Read the files it names. You’ll need to judge its work later.',
        'Read AGENTS.md and docs/architecture.md. Then explain, with file names, who holds the money between the payment and the payout of a booking.',
        'text',
      ],
      [
        'Run it together',
        'You only need Docker to see the whole platform.',
        'Start the stack with Docker Compose, load the demo data, and tell me which demo accounts I can sign in with.',
        'text',
      ],
      [
        'Make one small change',
        'Say what a user should see, and ask for a plan before the code.',
        'On a professional’s page, show how long they usually take to answer. Add it to the API with a test, then to the web page in four languages. Show me your plan first.',
        'text',
      ],
      [
        'Check, then propose',
        'The same checks run in CI. Read the whole diff yourself before you open the pull request.',
        'make lint typecheck test',
        'sh',
      ],
    ],
    rulesTitle: 'Rules for the assistant, and for you',
    rulesText: 'AI-assisted changes are welcome. They’re reviewed like any other change.',
    rules: [
      ['You answer for the code', 'Don’t send a change you can’t explain.'],
      [
        'Money is counted in whole centimes',
        'Never floating point, and only the bank’s signed message confirms a payment.',
      ],
      [
        'Generated files are regenerated',
        'Run make openapi after an API change, and commit what it writes.',
      ],
      [
        'Four languages, every time',
        'French is the reference. The layout must work in Arabic too.',
      ],
      ['Tests stay', 'Never skip or weaken one to get a green check.'],
      ['No secrets in a prompt or a commit', 'Demo accounts and fake values are enough.'],
    ],
    agents: 'Read AGENTS.md',
  },
  docs: {
    tutorial: ['Tutorial', 'Four chapters, from the first run to the first pull request'],
    'tutorial-1': ['1. Run it', 'Start the platform and look around in each role'],
    'tutorial-2': ['2. Follow a booking', 'Play both sides with curl and read the code behind'],
    'tutorial-3': ['3. Your first change', 'Build a small feature through every layer'],
    'tutorial-4': ['4. Where next', 'Pick a first contribution'],
    architecture: ['Architecture', 'Components, booking flow, money and decisions'],
    design: ['Brand guide', 'Logo, colours, type and icons'],
    scaling: ['Scaling and hosting', 'Three stages, costs, and going beyond Morocco'],
    development: ['Development', 'Set up, run and test each app'],
    mobile: ['Mobile app', 'The Flutter app: how to run it and how it is built'],
    configuration: ['Configuration', 'Every setting, its default and when you need it'],
    deployment: ['Deployment', 'Go live with HTTPS, backups and updates'],
    administration: [
      'Running the platform',
      'The back office, page by page, and what each decision does',
    ],
    api: ['Using the API', 'Sign in, book, handle errors and page through results'],
    'example-book-a-pro': ['Book a professional', 'A typed script that searches, prices and books'],
    contributing: ['Contribution guide', 'Branches, commits, reviews and tests'],
    'code-of-conduct': ['Code of conduct', 'How we treat each other'],
    security: ['Security policy', 'Report a vulnerability in private'],
    changelog: ['Changelog', 'What changed, version by version'],
  },
};
