// Renders the app's main screens with the demo data and real fonts, for the
// README and store listings. Not part of the test suite: run it from
// apps/mobile with
//
//   flutter test tool/screenshots --update-goldens
//
// The pictures land in docs/images/mobile/ at the repository root.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maalem/app.dart';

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
  final arabic = [
    '$root/engine/src/flutter/txt/third_party/fonts/NotoNaskhArabic-Regular.ttf',
    '/usr/share/fonts/truetype/noto/NotoNaskhArabic-Regular.ttf',
    '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',
  ].where((f) => File(f).existsSync()).take(1);
  final emoji = ['/usr/share/fonts/truetype/noto/NotoColorEmoji.ttf'].where((f) => File(f).existsSync());
  await _loadFont('Roboto', [
    for (final w in ['Regular', 'Medium', 'Bold']) '$material/Roboto-$w.ttf',
  ]);
  // The theme lists these as fallbacks for Arabic text and emoji.
  await _loadFont('Noto Naskh Arabic', [...arabic]);
  await _loadFont('Noto Color Emoji', [...emoji]);
  await _loadFont('MaterialIcons', ['$material/MaterialIcons-Regular.otf']);
}

Future<void> _shot(WidgetTester tester, String name) async {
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
    await app.go(tester, '/bookings/MLM-8GHDYF');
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
}
