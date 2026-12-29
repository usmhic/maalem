import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:maalem/ui/l10n.dart';
import 'package:maalem/ui/widgets/adaptive.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_backend.dart';
import 'support/harness.dart';

const _phones = TargetPlatformVariant({TargetPlatform.android, TargetPlatform.iOS});

void main() {
  testWidgets('home shows categories and recommended pros to a visitor', (tester) async {
    final app = await pumpApp(tester);

    expect(find.text('Des pros de confiance, près de chez vous'), findsOneWidget);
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

    final ref = (fixture('booking_awaiting_payment')! as Map<String, Object?>)['reference'];
    await app.go(tester, '/bookings/$ref');
    expect(app.router.state.uri.path, '/login');

    await tester.enterText(find.byType(TextFormField).at(0), 'amina@demo.maalem.ma');
    await tester.enterText(find.byType(TextFormField).at(1), 'maalem-demo');
    await tester.tap(find.widgetWithText(FilledButton, 'Se connecter'));
    await tester.pumpAndSettle();

    expect(app.session.isSignedIn, isTrue);
    expect(app.router.state.uri.path, '/bookings/$ref');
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

  testWidgets('a visitor asks for a link to reset a forgotten password', (tester) async {
    final app = await pumpApp(tester);
    Object? asked;
    app.backend.routes['POST /auth/password/forgot'] = (request) {
      asked = jsonDecode(request.body);
      return {'ok': true};
    };

    await app.go(tester, '/login');
    await tester.tap(find.text('Mot de passe oublié ?'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'amina@demo.maalem.ma');
    await tester.tap(find.widgetWithText(FilledButton, 'Envoyer le lien'));
    await tester.pumpAndSettle();

    expect(asked, {'email': 'amina@demo.maalem.ma'});
    expect(find.textContaining('amina@demo.maalem.ma'), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
  });

  testWidgets('a customer sends a booking and lands on it', variant: _phones, (tester) async {
    final app = await pumpApp(tester, signedIn: true);
    final booking = fixture('booking_awaiting_payment')! as Map<String, Object?>;
    Object? sent;
    app.backend.routes['POST /bookings'] = (request) {
      sent = jsonDecode(request.body);
      return booking;
    };
    await _sendBooking(tester, app);

    expect(sent, containsPair('description', 'Le robinet fuit depuis ce matin'));
    expect(app.router.state.uri.path, '/bookings/${booking['reference']}');
  });

  for (final (what, failure) in [
    ('when its answer got lost', http.ClientException('Connection closed')),
    ('when a second try finds the time taken', FakeError(409, 'slot_unavailable')),
  ]) {
    testWidgets('a booking that was made after all opens $what', (tester) async {
      final app = await pumpApp(tester, signedIn: true);
      final list = fixture('bookings_active')! as Map<String, Object?>;
      final booking = (list['items']! as List<Object?>).first! as Map<String, Object?>;
      final mine = {
        ...booking,
        'scheduled_start': '2027-01-04T08:00:00Z',
        'counterpart': {...booking['counterpart']! as Map<String, Object?>, 'slug': 'youssef-plomberie'},
      };
      app.backend.routes['POST /bookings'] = (_) => throw failure;
      app.backend.routes['GET /bookings'] = (_) => {
        ...list,
        'items': [mine],
      };
      await _sendBooking(tester, app);

      expect(app.router.state.uri.path, '/bookings/${booking['reference']}');
    });

    testWidgets('a booking that was not made keeps the form $what', (tester) async {
      final app = await pumpApp(tester, signedIn: true);
      app.backend.routes['POST /bookings'] = (_) => throw failure;
      await _sendBooking(tester, app);

      expect(app.router.state.uri.path, '/pros/youssef-plomberie/book');
      expect(find.byType(SnackBar), findsOneWidget);
    });
  }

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

    expect(find.text('مهنيون موثوقون بالقرب منك'), findsOneWidget);
    final direction = Directionality.of(tester.element(find.text('مهنيون موثوقون بالقرب منك')));
    expect(direction, TextDirection.rtl);
  });

  testWidgets('English and Spanish read left to right', (tester) async {
    for (final (language, title) in [
      ('en', 'Trusted pros, close to you'),
      ('es', 'Profesionales de confianza, cerca de ti'),
    ]) {
      await pumpApp(tester, language: language);
      expect(find.text(title), findsOneWidget);
      expect(Directionality.of(tester.element(find.text(title))), TextDirection.ltr);
    }
  });

  testWidgets('the home page lists the cities and searches one', (tester) async {
    final app = await pumpApp(tester);
    final chip = find.widgetWithText(ActionChip, 'Marrakech');
    await tester.ensureVisible(chip);
    await tester.pumpAndSettle();
    await tester.tap(chip);
    await tester.pumpAndSettle();
    expect(app.router.state.uri.toString(), '/pros?city=marrakech');
    final searches = app.backend.requests.where((r) => r.url.path.endsWith('/providers'));
    expect(searches.last.url.queryParameters['city'], 'marrakech');
  });

  testWidgets('signing out returns to the signed-out account tab', (tester) async {
    final app = await pumpApp(tester, signedIn: true);
    await app.go(tester, '/account');
    expect(find.text('Connectez-vous pour gérer votre compte.'), findsNothing);

    await app.session.logout();
    await tester.pumpAndSettle();
    expect(find.text('Connectez-vous pour gérer votre compte.'), findsOneWidget);
  });

  testWidgets('an app opened without signal finds the account when it comes back', (tester) async {
    final backend = FakeBackend();
    final me = backend.routes['GET /me']!;
    backend.routes['GET /me'] = (_) => throw FakeError(503, 'unavailable');
    final app = await pumpApp(tester, signedIn: true, backend: backend);
    expect(app.session.isSignedIn, isFalse);

    backend.routes['GET /me'] = me;
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(app.session.isSignedIn, isTrue);
  });

  testWidgets('counts follow the plural of the language', (tester) async {
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    final fr = await AppLocalizations.delegate.load(const Locale('fr'));
    final ar = await AppLocalizations.delegate.load(const Locale('ar'));
    expect([en.commonJobs(1), en.commonJobs(2)], ['1 job', '2 jobs']);
    expect([fr.commonJobs(0), fr.commonJobs(2)], ['0 intervention', '2 interventions']);
    expect([ar.commonJobs(2), ar.commonJobs(5)], ['خدمتان منجزتان', '5 خدمات منجزة']);
  });
}

/// Fill in the booking form of a professional as a person would, and send it.
Future<void> _sendBooking(WidgetTester tester, TestApp app) async {
  final fees = (fixture('booking_awaiting_payment')! as Map<String, Object?>)['fees'];
  app.backend.routes['GET /providers/youssef-plomberie/availability'] = (_) => [
    {
      'date': '2027-01-04',
      'slots': ['2027-01-04T09:00:00+01:00', '2027-01-04T09:30:00+01:00'],
    },
  ];
  app.backend.routes['POST /bookings/estimate'] = (_) => {
    'title': 'Réparation de fuite',
    'on_quote': false,
    'duration_minutes': 60,
    'fees': fees,
  };
  final page = find.byType(Scrollable).first;
  final submit = find.widgetWithText(FilledButton, 'Envoyer la demande');

  await app.go(tester, '/pros/youssef-plomberie/book?service=1');
  await tester.tap(find.byType(ChoiceChip).first);
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(find.text('Quartier'), 200, scrollable: page);
  await tester.tap(find.byType(ChoiceField<String>));
  await tester.pumpAndSettle();
  await tester.tap(find.text('California'));
  await tester.pumpAndSettle();
  await tester.enterText(find.widgetWithText(TextFormField, 'Adresse'), '12 rue de la Liberté');
  await tester.scrollUntilVisible(submit, 200, scrollable: page);
  await tester.enterText(find.byType(TextFormField).last, 'Le robinet fuit depuis ce matin');
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(submit, 200, scrollable: page);
  await tester.pumpAndSettle();
  await tester.tap(submit);
  await tester.pumpAndSettle();
}
