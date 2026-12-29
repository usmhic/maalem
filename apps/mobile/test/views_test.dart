import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_backend.dart';
import 'support/harness.dart';

/// The two versions of the app, for customers and for professionals, and the way into each.
void main() {
  Map<String, Object?> tokens(String me) => {
    'access_token': 'access-1',
    'refresh_token': 'refresh-1',
    'user': fixture(me),
  };

  Future<void> tapText(WidgetTester tester, String text) async {
    final it = find.text(text).last;
    await tester.ensureVisible(it);
    await tester.pumpAndSettle();
    await tester.tap(it);
    await tester.pumpAndSettle();
  }

  List<String> tabs(WidgetTester tester) => [
    for (final tab in tester.widgetList<NavigationDestination>(find.byType(NavigationDestination))) tab.label,
  ];

  group('someone new', () {
    testWidgets('picks a language and looks around as a customer, and is not asked again', (tester) async {
      final app = await pumpApp(tester, newPhone: true);
      expect(app.router.state.uri.path, '/welcome');

      await tapText(tester, 'English');
      await tapText(tester, 'I need a pro');
      expect(app.router.state.uri.path, '/');
      expect(tabs(tester), ['Explore', 'Bookings', 'Messages', 'Account']);
      expect((await SharedPreferences.getInstance()).getBool('maalem.welcomed'), isTrue);
    });

    testWidgets('becomes a professional: an account, a trade, then their own app', (tester) async {
      final app = await pumpApp(tester, newPhone: true);
      Map<String, Object?>? account;
      Map<String, Object?>? profile;
      app.backend.routes['POST /auth/register'] = (request) {
        account = jsonDecode(request.body) as Map<String, Object?>;
        return tokens('me_customer');
      };
      app.backend.routes['GET /me'] = (_) => fixture(profile == null ? 'me_customer' : 'me_provider');
      app.backend.routes['POST /pro/profile'] = (request) {
        profile = jsonDecode(request.body) as Map<String, Object?>;
        return fixture('pro_profile');
      };

      await tapText(tester, 'Je suis un pro');
      expect(app.router.state.uri.path, '/register');
      await tester.enterText(find.widgetWithText(TextFormField, 'Nom et prénom'), 'Amina Customer');
      await tester.enterText(find.widgetWithText(TextFormField, 'E-mail'), 'amina@demo.maalem.ma');
      await tester.enterText(find.widgetWithText(TextFormField, 'Mot de passe'), 'maalem-demo');
      await tapText(tester, 'Votre ville');
      await tapText(tester, 'Tanger');
      await tapText(tester, 'Créer mon compte');
      expect(account, containsPair('city', 'tanger'));
      expect(app.router.state.uri.path, '/pro/onboarding');

      expect(find.widgetWithText(TextField, 'Amina Customer'), findsOneWidget);
      await tapText(tester, 'Plomberie');
      await tester.scrollUntilVisible(find.text('Créer mon profil'), 300, scrollable: find.byType(Scrollable).first);
      await tapText(tester, 'Créer mon profil');
      expect(profile, containsPair('city', 'tanger'));
      expect(profile, containsPair('categories', ['plomberie']));
      expect(profile, containsPair('languages', ['fr']));
      expect(profile, containsPair('accepts_consultations', false));
      expect(app.router.state.uri.path, '/pro');
      expect(tabs(tester), ['Accueil', 'Demandes', 'Messages', 'Revenus', 'Compte']);
    });

    testWidgets('changes their mind on the form and stays a customer', (tester) async {
      final app = await pumpApp(tester, newPhone: true);
      app.backend.routes['POST /auth/register'] = (_) => tokens('me_customer');

      await tapText(tester, 'Je suis un pro');
      await tester.enterText(find.widgetWithText(TextFormField, 'Nom et prénom'), 'Amina Customer');
      await tapText(tester, 'Je cherche un pro');
      await tester.enterText(find.widgetWithText(TextFormField, 'E-mail'), 'amina@demo.maalem.ma');
      await tester.enterText(find.widgetWithText(TextFormField, 'Mot de passe'), 'maalem-demo');
      await tapText(tester, 'Créer mon compte');
      expect(app.router.state.uri.path, '/');
      expect(tabs(tester), hasLength(4));
    });

    testWidgets('with an account lands in their own version', (tester) async {
      final app = await pumpApp(tester, newPhone: true);
      app.backend.routes['POST /auth/login'] = (_) => tokens('me_provider');

      await tapText(tester, 'J’ai déjà un compte');
      await tester.enterText(find.widgetWithText(TextFormField, 'E-mail'), 'youssef.plombier@demo.maalem.ma');
      await tester.enterText(find.widgetWithText(TextFormField, 'Mot de passe'), 'maalem-demo');
      await tapText(tester, 'Se connecter');
      expect(app.router.state.uri.path, '/pro');
    });
  });

  group('a professional', () {
    testWidgets('looks for one as a customer, and the phone remembers', (tester) async {
      final app = await pumpApp(tester, signedIn: true, provider: true);
      expect(app.router.state.uri.path, '/pro');

      await tapText(tester, 'Compte');
      await tapText(tester, 'Trouver un pro');
      expect(app.router.state.uri.path, '/');
      expect(tabs(tester), hasLength(4));
      expect((await SharedPreferences.getInstance()).getBool('maalem.asCustomer'), isTrue);

      await tapText(tester, 'Compte');
      await tapText(tester, 'Espace pro');
      expect(app.router.state.uri.path, '/pro');
      expect((await SharedPreferences.getInstance()).getBool('maalem.asCustomer'), isFalse);
    });

    testWidgets('sees customers in one version and other professionals in the other', (tester) async {
      final app = await pumpApp(tester, signedIn: true, provider: true);
      await app.go(tester, '/pro/messages');
      expect(find.text('Omar Client'), findsOneWidget);
      expect(find.text('Karim Électricité'), findsNothing);

      await tapText(tester, 'Compte');
      await tapText(tester, 'Trouver un pro');
      await tapText(tester, 'Messages');
      expect(find.text('Omar Client'), findsNothing);
      expect(find.text('Karim Électricité'), findsOneWidget);
    });

    testWidgets('opens a payout from a notification, even while looking around as a customer', (tester) async {
      final app = await pumpApp(tester, signedIn: true, provider: true);
      final list = fixture('notifications')! as Map<String, Object?>;
      final one = (list['items']! as List<Object?>).first! as Map<String, Object?>;
      app.backend.routes['GET /notifications'] = (_) => {
        ...list,
        'count': 1,
        'items': [
          {
            ...one,
            'title': 'Virement effectué',
            'data': {'path': '/pro/earnings'},
          },
        ],
      };
      await tapText(tester, 'Compte');
      await tapText(tester, 'Trouver un pro');
      await tapText(tester, 'Compte');
      await tapText(tester, 'Notifications');
      await tapText(tester, 'Virement effectué');
      expect(app.router.state.uri.path, '/pro/earnings');
      expect(tabs(tester), hasLength(5));
    });

    testWidgets('corrects a refused profile and sends it again', (tester) async {
      final backend = FakeBackend(signedInAsProvider: true);
      var status = 'rejected';
      backend.routes['GET /pro/dashboard'] = (_) => {
        ...fixture('pro_dashboard')! as Map<String, Object?>,
        'status': status,
      };
      backend.routes['POST /pro/profile/submit'] = (_) {
        status = 'pending';
        return {'ok': true};
      };
      await pumpApp(tester, signedIn: true, backend: backend);
      expect(find.text('Corriger mon profil'), findsOneWidget);
      await tapText(tester, 'Renvoyer pour validation');
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 600));
      await tester.pumpAndSettle();
      expect(find.text('Renvoyer pour validation'), findsNothing);
      expect(find.textContaining('en cours de vérification'), findsOneWidget);
    });

    testWidgets('finds the next thing to set up on the first screen', (tester) async {
      final app = await pumpApp(tester, signedIn: true, provider: true);
      expect(find.text('3 sur 6'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Ajouter une photo'));
      await tester.pumpAndSettle();
      expect(app.router.state.uri.path, '/pro/profile');
    });
  });

  testWidgets('signing out leaves the professionals\' version', (tester) async {
    final app = await pumpApp(tester, signedIn: true, provider: true);
    await app.go(tester, '/pro/account');
    await app.session.logout();
    await tester.pumpAndSettle();
    expect(app.router.state.uri.path, '/account');
    expect(find.text('Connectez-vous pour gérer votre compte.'), findsOneWidget);
  });
}
