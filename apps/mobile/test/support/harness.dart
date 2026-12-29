import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:maalem/app.dart';
import 'package:maalem/routing/router.dart';
import 'package:maalem/state/language.dart';
import 'package:maalem/state/session.dart';
import 'package:maalem/state/view.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_backend.dart';

/// The app running against a [FakeBackend], as a test drives it.
class TestApp {
  TestApp(this.backend, this.session, this.router, this.language);

  final FakeBackend backend;
  final Session session;
  final GoRouter router;
  final LanguageController language;

  /// Open [location] and wait for its data to load.
  Future<void> go(WidgetTester tester, String location) async {
    router.go(location);
    await tester.pumpAndSettle();
  }

  /// The requests the app sent, as `METHOD /path`.
  List<String> get sent => [for (final r in backend.requests) '${r.method} ${r.url.path.replaceFirst('/api/v1', '')}'];
}

/// Screens to try the app on, in the units Flutter lays out in.
const phone = Size(390, 844);
const smallPhone = Size(320, 568);
const phoneOnItsSide = Size(844, 390);
const tablet = Size(800, 1280);
const tabletOnItsSide = Size(1366, 1024);

/// Start the app in a [window], signed in or not, in [language]. On a [newPhone] it opens for the first time.
Future<TestApp> pumpApp(
  WidgetTester tester, {
  bool signedIn = false,
  bool provider = false,
  String language = 'fr',
  FakeBackend? backend,
  Size window = phone,
  bool dark = false,
  bool newPhone = false,
}) async {
  SharedPreferences.setMockInitialValues({});
  await initializeDateFormatting('fr_MA');
  await initializeDateFormatting('ar_MA');
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = window * 3;
  tester.platformDispatcher.platformBrightnessTestValue = dark ? Brightness.dark : Brightness.light;
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  addTearDown(tester.view.reset);

  final fake = backend ?? FakeBackend(signedInAsProvider: provider);
  final api = await fake.api(signedIn: signedIn);
  final session = Session(api);
  final view = ViewController(session, welcomed: !newPhone);
  final router = buildRouter(session, view);
  final controller = LanguageController(initial: language);
  await tester.pumpWidget(MaalemApp(api: api, session: session, language: controller, view: view, router: router));
  await session.restore();
  await tester.pumpAndSettle();
  return TestApp(fake, session, router, controller);
}
