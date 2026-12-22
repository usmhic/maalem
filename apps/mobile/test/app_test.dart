import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_backend.dart';
import 'support/harness.dart';

void main() {
  testWidgets('home shows categories and recommended pros to a visitor', (tester) async {
    final app = await pumpApp(tester);

    expect(find.text('Des pros de confiance, près de chez vous à Tanger'), findsOneWidget);
    expect(find.text('Plomberie'), findsWidgets);
    await tester.scrollUntilVisible(find.text('Youssef Plomberie'), 300, scrollable: find.byType(Scrollable).first);
    expect(find.text('Youssef Plomberie'), findsOneWidget);
    expect(app.sent, isNot(contains('GET /me')));
  });

  testWidgets('a visitor is sent to sign in and comes back to the booking', (tester) async {
    final app = await pumpApp(tester);
    app.backend.routes['POST /auth/login'] = (request) {
      final body = jsonDecode(request.body) as Map<String, Object?>;
      if (body['password'] != 'maalem-demo') throw FakeError(400, 'invalid_credentials');
      return {'access_token': 'access-1', 'refresh_token': 'refresh-1', 'user': fixture('me_customer')};
    };

    await app.go(tester, '/bookings/MLM-8GHDYF');
    expect(app.router.state.uri.path, '/login');

    await tester.enterText(find.byType(TextFormField).at(0), 'amina@demo.maalem.ma');
    await tester.enterText(find.byType(TextFormField).at(1), 'maalem-demo');
    await tester.tap(find.widgetWithText(FilledButton, 'Se connecter'));
    await tester.pumpAndSettle();

    expect(app.session.isSignedIn, isTrue);
    expect(app.router.state.uri.path, '/bookings/MLM-8GHDYF');
    expect(find.textContaining('Payer'), findsOneWidget);
  });

  testWidgets('login shows the error and stays put on wrong credentials', (tester) async {
    final app = await pumpApp(tester);
    app.backend.routes['POST /auth/login'] = (_) => throw FakeError(400, 'invalid_credentials');

    await app.go(tester, '/login');
    await tester.enterText(find.byType(TextFormField).at(0), 'amina@demo.maalem.ma');
    await tester.enterText(find.byType(TextFormField).at(1), 'wrong-password');
    await tester.tap(find.widgetWithText(FilledButton, 'Se connecter'));
    await tester.pumpAndSettle();

    expect(app.session.isSignedIn, isFalse);
    expect(app.router.state.uri.path, '/login');
  });

  testWidgets('a provider accepts a pending request', (tester) async {
    final app = await pumpApp(tester, signedIn: true, provider: true);
    final pending = fixture('pro_booking_pending')! as Map<String, Object?>;
    final ref = pending['reference'];
    app.backend.routes['POST /pro/bookings/$ref/accept'] = (_) => {...pending, 'status': 'confirmed'};

    await app.go(tester, '/pro/bookings/$ref');
    expect(find.text('Refuser'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Accepter'));
    await tester.pumpAndSettle();
    // The sheet asks for an optional note; confirm it.
    await tester.tap(find.widgetWithText(FilledButton, 'Accepter').last);
    await tester.pumpAndSettle();

    expect(app.sent, contains('POST /pro/bookings/$ref/accept'));
  });

  testWidgets('customer screens are not offered the professional area', (tester) async {
    final app = await pumpApp(tester, signedIn: true);
    await app.go(tester, '/pro/services');
    expect(app.router.state.uri.path, '/pro/onboarding');
  });

  testWidgets('Arabic lays the app out right to left', (tester) async {
    await pumpApp(tester, language: 'ar');

    expect(find.text('مهنيون موثوقون بالقرب منك في طنجة'), findsOneWidget);
    final direction = Directionality.of(tester.element(find.text('مهنيون موثوقون بالقرب منك في طنجة')));
    expect(direction, TextDirection.rtl);
  });

  testWidgets('English and Spanish read left to right', (tester) async {
    for (final (language, title) in [
      ('en', 'Trusted pros, close to you in Tangier'),
      ('es', 'Profesionales de confianza, cerca de ti en Tánger'),
    ]) {
      await pumpApp(tester, language: language);
      expect(find.text(title), findsOneWidget);
      expect(Directionality.of(tester.element(find.text(title))), TextDirection.ltr);
    }
  });

  testWidgets('signing out returns to the signed-out account tab', (tester) async {
    final app = await pumpApp(tester, signedIn: true);
    await app.go(tester, '/account');
    expect(find.text('Connectez-vous pour gérer votre compte.'), findsNothing);

    await app.session.logout();
    await tester.pumpAndSettle();
    expect(find.text('Connectez-vous pour gérer votre compte.'), findsOneWidget);
  });
}
