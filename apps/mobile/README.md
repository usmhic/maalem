# Maalem mobile app

The Flutter app for Android and iOS, in two versions. Customers find professionals, book and pay,
follow their bookings and message the professional; professionals answer
requests, manage their services, hours, profile and earnings. In French, Arabic
(right to left), English and Spanish, like the web app, with the same blue theme and
bundled fonts ([assets/fonts](assets/fonts/README.md)).

It talks to the same API as the web app (`apps/api`) and uses the same URLs for
its screens, so a notification's link opens the matching screen.

## Two versions, one app

The first time, the app asks what brings someone: looking for a professional, or being one. Customers
look around without an account; professionals create one, say what they do and where, and find the
next steps on their first screen (services, hours, pictures, bank account) while the team reviews
their profile. After that, `lib/state/view.dart` decides which version opens:

| Version       | Who gets it                                                     | Tabs                                        |
| ------------- | --------------------------------------------------------------- | ------------------------------------------- |
| Customers     | Visitors, customers, and professionals who look for a colleague | Explore, Bookings, Messages, Account        |
| Professionals | Accounts with a professional profile                            | Home, Requests, Messages, Earnings, Account |

A professional changes from one to the other in their account, and the phone remembers it. The team
has no version here: the back office is on the web only.

## Requirements

- Flutter 3.50 or newer (Dart 3.14)
- For Android: Android Studio or the Android SDK command-line tools, and JDK 21 (Android Studio ships one)
- For iOS: macOS with Xcode
- A running API (see the [development guide](../../docs/development.md));
  `uv run python manage.py seed_demo` loads demo accounts and bookings

## Run

```sh
flutter pub get
cp .env.example .env                       # then edit API_URL if needed
flutter run --dart-define-from-file=.env
```

Or set each value on the command line:

```sh
flutter run --dart-define=API_URL=http://10.0.2.2:8000     # Android emulator
flutter run --dart-define=API_URL=http://localhost:8000    # iOS simulator
```

| Setting   | Default                 | Meaning                                         |
| --------- | ----------------------- | ----------------------------------------------- |
| `API_URL` | `http://10.0.2.2:8000`  | Base URL of the API, without a trailing slash   |
| `WEB_URL` | `http://localhost:5173` | Public web app, for pages that only exist there |

## Talking to the API safely

- `API_URL` must be `https`. The only exceptions are the developer's own computer (`localhost`, `127.0.0.1` and
  the emulator's `10.0.2.2`). With any other address the app stops at once: see `lib/api/address.dart`.
  [docs/deployment.md](../../docs/deployment.md) sets up a server with a certificate.
- The session is kept encrypted by the Android Keystore or in the iOS Keychain, readable while the phone is
  unlocked, and is never part of a backup or moved to another phone.
- A request gives up after 20 seconds (a minute for pictures), redirects are not followed, and only a refusal
  by the API ends the session: a server in trouble or a lost signal does not sign anyone out.

Demo accounts (password `maalem-demo`): `amina@demo.maalem.ma` (customer) and
`youssef.plombier@demo.maalem.ma` (professional).

Payments open the API's checkout page in an in-app browser; the booking screen
refreshes when you come back. With the sandbox gateway, that page lets you
approve or refuse the payment.

## Native on each phone

The same screens take the shape people know from the rest of their phone: Cupertino on an iPhone,
Material 3 on Android, light or dark as the phone is set. `lib/ui/widgets/adaptive.dart` holds every piece
that differs (search box, segments, choice lists, date and time, questions, haptics) and `lib/routing/shell.dart`
the tab bar. Screens use those and never check the platform themselves. Spinners, pull to refresh and switches use
Flutter's own `.adaptive` widgets.

## Every screen size

`lib/ui/layout.dart` holds the rules, and `lib/ui/widgets/layout.dart` the pieces that follow them:

| Window             | What changes                                                 |
| ------------------ | ------------------------------------------------------------ |
| Phone              | One column, tabs below                                       |
| Phone on its side  | Tabs at the side, two columns, a shorter header              |
| Tablet, upright    | Cards and long pages in two columns                          |
| Tablet on its side | Tabs at the side under the logo, up to three cards on a line |

`Readable` keeps text and forms at a comfortable width, `TwoColumns` splits a long page, `CardGrid` and
`PagedList(cards: true)` put cards side by side. `test/layout_test.dart` opens every screen on each size, in French
and Arabic, and fails when something does not fit.

## Colours

`Brand` in `lib/theme.dart` has the brand's colours, and `context.tones` the ones with a meaning (waiting, done,
problem...) for day and night. Screens use those or the theme, never a colour of their own.
`test/theme_test.dart` checks that text stays easy to read on each of them.

## Checks

```sh
dart format --output=none --set-exit-if-changed lib test tool
flutter analyze
flutter test
```

The tests run the real screens against an in-memory API (`test/support/fake_backend.dart`)
that answers with responses recorded from the demo data. After changing the
API or the demo data, record them again against a local API:

```sh
python3 tool/capture_fixtures.py http://localhost:8000
```

Screenshots of the main screens, rendered from the same data, live in
[`docs/images/mobile`](../../docs/images/mobile). To update them:

```sh
flutter test tool/screenshots --update-goldens
```

On GitHub, `.github/workflows/mobile-native.yml` also installs the app on an iPhone simulator and an Android
emulator and follows the steps in `walkthrough/`: find a plumber, book, switch to Arabic, become a
professional, answer a request as one, then the main screens on
a small phone, a phone on its side and a tablet. Change them when a
screen or an English text they use changes. The pictures are in the run's artifacts, and in small at the end of
each job's log.

## Layout

```
lib/
  api/        HTTP client, address check, token storage, typed models and endpoints
  state/      session, language, which version of the app shows, and the scope that shares them
  ui/         screens, and widgets/ with the pieces they share; layout.dart for screen sizes;
              tabs.dart for the tabs of each version
  routing/    routes (the web app's URLs), who sees which, and the tab bar
  l10n/       app_{fr,ar,en,es}.arb (texts shared with the web app) and generated code
  format.dart money, dates in Moroccan time, category icons
  theme.dart  colours, fonts and component styles
```

A folder only uses the ones above it, which `test/layers_test.dart` checks. The long screens are folders of their
own: `ui/screens/{auth,booking,pro}`.

Texts come from the web app's dictionaries; add a key to all four `app_*.arb` files
(French is the template), then `flutter gen-l10n` (or any build) regenerates the code.

## Release builds

```sh
flutter build appbundle --dart-define=API_URL=https://maalem.example.com --dart-define=WEB_URL=https://maalem.example.com
flutter build ipa --dart-define=API_URL=https://maalem.example.com --dart-define=WEB_URL=https://maalem.example.com
```

Android release signing reads `android/key.properties` (never commit it):

```properties
storeFile=/path/to/upload-keystore.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

Without it, release builds are signed with the debug key, which is fine for
testing but not for the Play Store. On iOS, set your team in Xcode
(Runner > Signing & Capabilities). The app ids are `ma.maalem.app` on both
platforms; change them if you publish your own build.

App icons and start screens are drawn from the logo files in `brand/` by `tool/make_icons.py`; see
[docs/brand.md](../../docs/brand.md).
