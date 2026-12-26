import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maalem/ui/widgets/common.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_backend.dart';
import 'support/harness.dart';

const _phones = TargetPlatformVariant({TargetPlatform.android, TargetPlatform.iOS});

bool get _iPhone => defaultTargetPlatform == TargetPlatform.iOS;

void main() {
  testWidgets('each phone gets its own tab bar and search box', variant: _phones, (tester) async {
    await pumpApp(tester);

    expect(find.byType(CupertinoTabBar), _iPhone ? findsOneWidget : findsNothing);
    expect(find.byType(NavigationBar), _iPhone ? findsNothing : findsOneWidget);
    expect(find.byType(CupertinoSearchTextField), _iPhone ? findsOneWidget : findsNothing);
    expect(find.byType(SearchBar), _iPhone ? findsNothing : findsOneWidget);
  });

  testWidgets('the tabs open their screens', variant: _phones, (tester) async {
    final app = await pumpApp(tester, signedIn: true);
    await tester.tap(find.text('Compte'));
    await tester.pumpAndSettle();
    expect(app.router.state.uri.path, '/account');
  });

  testWidgets('a word typed at home becomes a search', variant: _phones, (tester) async {
    final app = await pumpApp(tester);
    await tester.enterText(find.byType(EditableText), 'fuite');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(app.router.state.uri.toString(), '/pros?q=fuite');
    final search = app.backend.requests.lastWhere((r) => r.url.path.endsWith('/providers'));
    expect(search.url.queryParameters['q'], 'fuite');
  });

  testWidgets('the city changes from its own button', variant: _phones, (tester) async {
    final app = await pumpApp(tester);
    await app.go(tester, '/pros');
    await tester.tap(find.widgetWithText(ActionChip, 'Tout le Maroc'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Marrakech'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ActionChip, 'Marrakech'), findsOneWidget);
    final search = app.backend.requests.lastWhere((r) => r.url.path.endsWith('/providers'));
    expect(search.url.queryParameters['city'], 'marrakech');

    // Dismissing the sheet is not a choice.
    await tester.tap(find.widgetWithText(ActionChip, 'Marrakech'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ActionChip, 'Marrakech'), findsOneWidget);
  });

  testWidgets('questions are asked the way the phone asks them', variant: _phones, (tester) async {
    await pumpApp(tester);
    final context = tester.element(find.byType(Scaffold).last);
    final answer = confirm(context, title: 'Supprimer ?', confirmLabel: 'Supprimer', danger: true);
    await tester.pumpAndSettle();
    expect(find.byType(CupertinoAlertDialog), _iPhone ? findsOneWidget : findsNothing);
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();
    expect(await answer, isTrue);

    final text = promptText(context, title: 'Motif', required: true);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).last, ' Absent ');
    await tester.pump();
    await tester.tap(find.text('Confirmer'));
    await tester.pumpAndSettle();
    expect(await text, 'Absent');
  });

  testWidgets('a day and a time are picked on either phone', variant: _phones, (tester) async {
    await pumpApp(tester);
    final picked = pickDateTime(tester.element(find.byType(Scaffold).last), days: 60);
    await tester.pumpAndSettle();
    if (_iPhone) {
      expect(find.byType(CupertinoDatePicker), findsOneWidget);
      await tester.tap(find.text('Confirmer'));
    } else {
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
    }
    await tester.pumpAndSettle();
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    expect(await picked, DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 9));
  });

  testWidgets('a long list can be searched, and a required choice is asked for', (tester) async {
    await pumpApp(tester);
    final form = GlobalKey<FormState>();
    String? chosen;
    final navigator = Navigator.of(tester.element(find.byType(Scaffold).last), rootNavigator: true);
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          body: SafeArea(
            child: Form(
              key: form,
              child: ChoiceField<String>(
                label: 'Quartier',
                value: null,
                options: {for (var i = 1; i <= 30; i++) 'q$i': 'Quartier $i'},
                onChanged: (v) => chosen = v,
                validator: (v) => v == null ? 'Obligatoire' : null,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(form.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Obligatoire'), findsOneWidget);

    await tester.tap(find.byType(ChoiceField<String>));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), '27');
    await tester.pumpAndSettle();
    expect(find.byType(ListTile), findsOneWidget);
    await tester.tap(find.text('Quartier 27'));
    await tester.pumpAndSettle();

    expect(chosen, 'q27');
    expect(form.currentState!.validate(), isTrue);
    expect(find.text('Quartier 27'), findsOneWidget);
  });

  testWidgets('bookings change list with segments on iPhone and tabs on Android', variant: _phones, (tester) async {
    final app = await pumpApp(tester, signedIn: true);
    await app.go(tester, '/bookings');
    expect(find.byType(TabBar), _iPhone ? findsNothing : findsOneWidget);

    await tester.tap(find.text('Historique'));
    await tester.pumpAndSettle();
    expect(app.backend.requests.last.url.queryParameters['scope'], 'past');
  });

  testWidgets('a tap beside the field, or a scroll, closes the keyboard', variant: _phones, (tester) async {
    final app = await pumpApp(tester, signedIn: true);
    await app.go(tester, '/account');

    await tester.tap(find.byType(TextField).at(1));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.tapAt(tester.getTopLeft(find.byType(AppBar)) + const Offset(8, 8));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isFalse);

    await tester.tap(find.byType(TextField).at(1));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -80));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('the language picker shows the language just chosen', variant: _phones, (tester) async {
    final app = await pumpApp(tester, signedIn: true);
    await app.go(tester, '/account');
    await tester.scrollUntilVisible(find.text('العربية'), 200, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(find.text('العربية'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(tester.widget<Segments<String>>(find.byType(Segments<String>)).value, 'ar');
  });

  testWidgets('the booking page is titled with the professional', (tester) async {
    final backend = FakeBackend();
    backend.routes['GET /providers/youssef-plomberie/availability'] = (_) => <Object?>[];
    final app = await pumpApp(tester, signedIn: true, backend: backend);
    await app.go(tester, '/pros/youssef-plomberie/book?kind=consultation');
    expect(tester.widget<AppBar>(find.byType(AppBar).last).title.toString(), contains('Youssef'));
  });
}
