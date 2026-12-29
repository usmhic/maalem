import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTabBar;
import 'package:flutter_test/flutter_test.dart';
import 'package:maalem/ui/widgets/booking_tile.dart';
import 'package:maalem/ui/widgets/provider_tile.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_backend.dart';
import 'support/harness.dart';

const _windows = {
  'a small phone': smallPhone,
  'a phone on its side': phoneOnItsSide,
  'a tablet': tablet,
  'a tablet on its side': tabletOnItsSide,
};

String _reference(String name) => (fixture(name)! as Map<String, Object?>)['reference']! as String;

/// Goes through the whole page at [path], so that every part of it is laid out, and tells what did not fit.
Future<void> _readAll(WidgetTester tester, String path) async {
  final pages = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down);
  for (var i = 0; i < 8 && pages.evaluate().isNotEmpty; i++) {
    await tester.drag(pages.first, const Offset(0, -400), warnIfMissed: false);
    await tester.pumpAndSettle();
  }
  final Object? problem = tester.takeException();
  expect(problem is FlutterError ? problem.toStringDeep() : problem, isNull, reason: path);
}

void main() {
  for (final MapEntry(key: name, value: window) in _windows.entries) {
    for (final language in ['fr', 'ar']) {
      testWidgets('a customer\'s screens fit $name ($language)', (tester) async {
        final app = await pumpApp(tester, signedIn: true, window: window, language: language, dark: language == 'ar');
        for (final path in [
          '/',
          '/pros',
          '/pros/youssef-plomberie',
          '/bookings',
          '/bookings/${_reference('booking_awaiting_payment')}',
          '/messages',
          '/account',
          '/notifications',
        ]) {
          await app.go(tester, path);
          await _readAll(tester, path);
        }
      });

      testWidgets('a professional\'s screens fit $name ($language)', (tester) async {
        final app = await pumpApp(
          tester,
          signedIn: true,
          provider: true,
          window: window,
          language: language,
          dark: language == 'ar',
        );
        for (final path in [
          '/pro',
          '/pro/bookings',
          '/pro/bookings/${_reference('pro_booking_pending')}',
          '/pro/services',
          '/pro/availability',
          '/pro/profile',
          '/pro/earnings',
          '/pro/reviews',
          '/pro/messages',
          '/pro/account',
        ]) {
          await app.go(tester, path);
          await _readAll(tester, path);
        }
      });
    }

    testWidgets('the first screens fit $name', (tester) async {
      for (final language in ['fr', 'ar']) {
        await pumpApp(tester, window: window, language: language, newPhone: true);
        await _readAll(tester, '/welcome');
      }
      final app = await pumpApp(tester, signedIn: true, window: window);
      await app.go(tester, '/pro/onboarding');
      await _readAll(tester, '/pro/onboarding');
    });

    testWidgets('the forms to sign in fit $name', (tester) async {
      final app = await pumpApp(tester, window: window);
      for (final path in ['/login', '/register', '/forgot-password', '/account', '/bookings']) {
        await app.go(tester, path);
        await _readAll(tester, path);
      }
    });

    testWidgets('the search filters fit $name', (tester) async {
      final app = await pumpApp(tester, window: window);
      await app.go(tester, '/pros');
      await tester.tap(find.byIcon(Icons.tune));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byType(FilledButton).last);
      await tester.pumpAndSettle();
      expect(find.byType(FilledButton).last.hitTestable(), findsOneWidget);
    });
  }

  testWidgets('tabs sit below on a phone and at the side where there is room', (tester) async {
    await pumpApp(tester);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);

    for (final window in [phoneOnItsSide, tabletOnItsSide]) {
      tester.view.physicalSize = window * 3;
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.byType(NavigationRail), findsOneWidget);
    }

    // Held upright again, with the tabs back below.
    tester.view.physicalSize = phone * 3;
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('an iPad has the tabs at the side too', (tester) async {
    final app = await pumpApp(tester, signedIn: true, window: tabletOnItsSide);
    expect(find.byType(CupertinoTabBar), findsNothing);
    await tester.tap(find.descendant(of: find.byType(NavigationRail), matching: find.text('Réservations')));
    await tester.pumpAndSettle();
    expect(app.router.state.uri.path, '/bookings');
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('Arabic puts the tabs on the right', (tester) async {
    await pumpApp(tester, window: tabletOnItsSide, language: 'ar');
    expect(tester.getTopRight(find.byType(NavigationRail)).dx, tabletOnItsSide.width);
  });

  testWidgets('cards share a line where they fit', (tester) async {
    final app = await pumpApp(tester, signedIn: true, window: tabletOnItsSide);
    for (final (path, tile) in [('/pros', ProviderTile), ('/bookings', BookingTile)]) {
      await app.go(tester, path);
      final tiles = find.byType(tile);
      expect(tester.getTopLeft(tiles.at(1)).dy, tester.getTopLeft(tiles.at(0)).dy, reason: path);

      tester.view.physicalSize = phone * 3;
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(tiles.at(1)).dy, greaterThan(tester.getTopLeft(tiles.at(0)).dy), reason: path);
      tester.view.physicalSize = tabletOnItsSide * 3;
    }
  });
}
