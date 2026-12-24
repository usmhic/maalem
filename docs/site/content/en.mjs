export default {
  name: 'Maalem',
  meta: {
    title: 'Find and book a trusted tradesperson in Morocco',
    description:
      'Find a plumber, an electrician or a painter in your city, book a time and pay online. A free, open source marketplace for Morocco, in French, English, Arabic and Spanish.',
    tagline: 'A maalem is a master of a trade: the one you call because they do it properly.',
  },
  hero: {
    title: 'The right hands for the job.',
    lead: 'Maalem finds you a checked professional in your city, books the time and keeps your payment safe until the work is done.',
    cta: 'See it work',
    cta2: 'Run it yourself',
  },
  strip: [
    'Plumbing',
    'Electricity',
    'Air conditioning',
    'Appliances',
    'Painting',
    'Carpentry',
    'Masonry and tiling',
    'Locksmithing',
    'Waterproofing',
    'Cleaning',
    'Gardening',
    'Moving',
  ],
  steps: {
    title: 'From the leak to the last screw',
    lead: 'These are real screens, taken from the app with its demo data.',
    items: [
      [
        'Say what you need',
        'Pick a trade and a city: Casablanca, Rabat, Marrakech, Tangier, Fès or Agadir.',
      ],
      [
        'Compare',
        'Price, rating, district and jobs done, for professionals our staff have approved.',
      ],
      [
        'Choose a person',
        'Their services, prices, reviews and photos, and the times they are really free.',
      ],
      ['Book and pay', 'Once they accept, pay online. The money waits until the job is done.'],
      [
        'On the other side',
        'The professional sees requests, today’s jobs and earnings on one page.',
      ],
    ],
  },
  play: {
    title: 'Slide a booking along the rule',
    text: 'A leak to repair, 250 MAD. Drag the slider to see who acts and where the money is at each step.',
    slider: 'Step of the booking',
    people: ['Customer has paid', 'Maalem holds', 'Professional received'],
    stops: [
      [
        'Requested',
        'The customer picks a service and a free slot. The professional has 24 hours to answer.',
      ],
      ['Accepted', 'The slot is kept. The customer has 24 hours to pay the price plus a 5% fee.'],
      [
        'Paid',
        'The bank confirms with a signed message. Maalem holds the money, and the visit is on.',
      ],
      [
        'Done',
        'The customer confirms, or has 48 hours to open a dispute. After that the earnings are released.',
      ],
      [
        'Paid out',
        'The professional asks for a payout and receives the price less a 10% commission.',
      ],
    ],
  },
  features: {
    title: 'A marketplace, not a phone book',
    items: [
      ['Search that narrows down', 'By trade, city, district, price and rating.'],
      [
        'Money in safe hands',
        'Paid online, held during the job, refunded by clear rules if it is cancelled.',
      ],
      [
        'Prices up front',
        'Fixed, by the hour, by the square metre, or on quote. The fee shows before you book.',
      ],
      [
        'A workshop for professionals',
        'Requests, weekly hours, time off, quotes, reviews, earnings and payouts.',
      ],
      [
        'Ask first',
        'A chat and short paid consultations, for when you’re not sure what is broken.',
      ],
      [
        'Someone to turn to',
        'Staff approve every professional and settle disputes from their own back office.',
      ],
      [
        'Web, Android and iOS',
        'The same bookings everywhere, and the web pages work even without JavaScript.',
      ],
    ],
  },
  langs: {
    title: 'Four languages, both directions',
    text: 'French, English, Arabic and Spanish. One typeface family draws both scripts, and the whole layout turns around for Arabic.',
  },
  cases: {
    title: 'Who it’s for',
    items: [
      {
        who: 'Customers',
        title: 'Water on the floor, new in the city',
        points: [
          'See who is free this week',
          'Know the price before the visit',
          'Pay without handing over cash',
        ],
      },
      {
        who: 'Professionals',
        title: 'Good at the trade, tired of phone calls',
        points: [
          'Choose hours and districts',
          'Get booked jobs, already paid',
          'Build a reputation that follows you',
        ],
      },
      {
        who: 'Cities and networks',
        title: 'A local service to launch',
        points: [
          'Host your own marketplace',
          'Set fees by city and by trade',
          'Open a new city without code',
        ],
      },
    ],
  },
  tryit: {
    title: 'Open the workshop on your machine',
    text: 'Two commands start the whole platform and fill it with eight professionals in six cities. You only need Docker.',
    cta: 'Follow the tutorial',
    after:
      'Sign in as amina@demo.maalem.ma (customer), youssef.plombier@demo.maalem.ma (professional) or staff@demo.maalem.ma. The password is maalem-demo.',
  },
  next: { tech: 'How it’s built', contribute: 'Take part', docs: 'Read the guides' },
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
          'One codebase, tokens in the phone’s secure storage, and the same paths as the web.',
        ],
        tests: [
          'Tests',
          'Against a real PostgreSQL for the API, and through real screens for the mobile app.',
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
    configuration: ['Configuration', 'Every setting, its default and when you need it'],
    deployment: ['Deployment', 'Go live with HTTPS, backups and updates'],
    api: ['Using the API', 'Sign in, book, handle errors and page through results'],
    'example-book-a-pro': ['Book a professional', 'A typed script that searches, prices and books'],
    contributing: ['Contribution guide', 'Branches, commits, reviews and tests'],
    'code-of-conduct': ['Code of conduct', 'How we treat each other'],
    security: ['Security policy', 'Report a vulnerability in private'],
    changelog: ['Changelog', 'What changed, version by version'],
  },
};
