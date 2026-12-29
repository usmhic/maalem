// Renders the app's main screens with the demo data and real fonts, for the
// README and store listings. Not part of the test suite: run it from
// apps/mobile with
//
//   flutter test tool/screenshots --update-goldens
//
// The pictures land in docs/images/mobile/ at the repository root, and the phones and tablet of the
// website in docs/site/shots/<language>/, where `npm run app-pictures` packs them.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maalem/app.dart';
import 'package:material_ui/material_ui.dart';

import '../../test/support/fake_backend.dart';
import '../../test/support/harness.dart';

const _out = '../../../../docs/images/mobile';

Future<void> _loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final file in files) {
    loader.addFont(Future.value(ByteData.sublistView(File(file).readAsBytesSync())));
  }
  await loader.load();
}

Future<void> _loadFonts() async {
  final root = Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter';
  final material = '$root/bin/cache/artifacts/material_fonts';
  // The app's own font, as listed in pubspec.yaml.
  await _loadFont('IBMPlexSansArabic', [
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) 'assets/fonts/IBMPlexSansArabic-$w.ttf',
  ]);
  await _loadFont('MaterialIcons', ['$material/MaterialIcons-Regular.otf']);
}

Future<void> _shot(WidgetTester tester, String name) async {
  await tester.pumpAndSettle();
  // Pictures decode outside the test's fake clock: wait for them for real.
  await tester.runAsync(() async {
    for (final image in find.byType(Image).evaluate()) {
      await precacheImage((image.widget as Image).image, image);
    }
  });
  await tester.pumpAndSettle();
  await expectLater(find.byType(MaalemApp), matchesGoldenFile('$_out/$name.png'));
}

void main() {
  setUpAll(_loadFonts);

  Future<TestApp> start(
    WidgetTester tester, {
    bool signedIn = false,
    bool provider = false,
    String language = 'fr',
  }) async {
    final app = await pumpApp(tester, signedIn: signedIn, provider: provider, language: language);
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    return app;
  }

  testWidgets('home', (tester) async {
    await start(tester);
    await _shot(tester, '01-home');
  });

  testWidgets('provider', (tester) async {
    final app = await start(tester);
    await app.go(tester, '/pros/youssef-plomberie');
    await _shot(tester, '02-provider');
  });

  testWidgets('bookings', (tester) async {
    final app = await start(tester, signedIn: true);
    await app.go(tester, '/bookings');
    await _shot(tester, '03-bookings');
  });

  testWidgets('booking to pay', (tester) async {
    final app = await start(tester, signedIn: true);
    final ref = (fixture('booking_awaiting_payment')! as Map<String, Object?>)['reference'];
    await app.go(tester, '/bookings/$ref');
    await _shot(tester, '04-booking-payment');
  });

  testWidgets('pro dashboard', (tester) async {
    final app = await start(tester, signedIn: true, provider: true);
    await app.go(tester, '/pro');
    await _shot(tester, '05-pro-dashboard');
  });

  testWidgets('pro request', (tester) async {
    final app = await start(tester, signedIn: true, provider: true);
    final ref = (fixture('pro_booking_pending')! as Map<String, Object?>)['reference'];
    await app.go(tester, '/pro/bookings/$ref');
    await _shot(tester, '06-pro-request');
  });

  testWidgets('home in Arabic', (tester) async {
    await start(tester, language: 'ar');
    await _shot(tester, '07-home-ar');
  });

  testWidgets('home in English', (tester) async {
    await start(tester, language: 'en');
    await _shot(tester, '08-home-en');
  });

  testWidgets('provider in Spanish', (tester) async {
    final app = await start(tester, language: 'es');
    await app.go(tester, '/pros/youssef-plomberie');
    await _shot(tester, '09-provider-es');
  });

  testWidgets('provider in Arabic', (tester) async {
    final app = await start(tester, language: 'ar');
    await app.go(tester, '/pros/youssef-plomberie');
    await _shot(tester, '10-provider-ar');
  });

  testWidgets('home on a tablet', (tester) async {
    final app = await pumpApp(tester, window: tabletOnItsSide);
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = tabletOnItsSide * 2;
    await app.go(tester, '/');
    await _shot(tester, '11-home-tablet');
  });

  testWidgets('provider at night', (tester) async {
    final app = await pumpApp(tester, dark: true);
    await app.go(tester, '/pros/youssef-plomberie');
    await _shot(tester, '12-provider-night');
  });

  testWidgets('first run', (tester) async {
    await pumpApp(tester, newPhone: true);
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    await _shot(tester, '13-welcome');
  });

  // The website's phones and its tablet: the same screens in each language.
  for (final language in ['fr', 'en', 'ar', 'es']) {
    testWidgets('website, $language', (tester) async {
      Future<void> shot(String name) => _shot(tester, '../../site/shots/$language/$name');

      final customer = await start(tester, signedIn: true, language: language);
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = const Size(780, 1688);
      final ref = (fixture('booking_awaiting_payment')! as Map<String, Object?>)['reference'];
      await shot('phone-home');
      await customer.go(tester, '/pros');
      await shot('phone-search');
      await customer.go(tester, '/pros/youssef-plomberie');
      await shot('phone-pro');
      await customer.go(tester, '/bookings/$ref');
      await shot('phone-booking');
    });

    testWidgets('website, tablet, $language', (tester) async {
      final app = await pumpApp(tester, window: const Size(1280, 800), dark: true, language: language);
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = const Size(2560, 1600);
      await app.go(tester, '/');
      await _shot(tester, '../../site/shots/$language/tablet-home');
    });

    testWidgets('website, dashboard, $language', (tester) async {
      final pro = await start(tester, signedIn: true, provider: true, language: language);
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = const Size(780, 1688);
      await pro.go(tester, '/pro');
      await _shot(tester, '../../site/shots/$language/phone-dashboard');
    });
  }
}
