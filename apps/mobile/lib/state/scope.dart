import 'package:flutter/widgets.dart';

import '../api/maalem_api.dart';
import 'language.dart';
import 'session.dart';
import 'view.dart';

/// Makes the API, the session, the language and the version of the app available to every screen.
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.api,
    required this.session,
    required this.language,
    required this.view,
    required super.child,
  });

  final MaalemApi api;
  final Session session;
  final LanguageController language;
  final ViewController view;

  static AppScope of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope above this widget.');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      api != oldWidget.api || session != oldWidget.session || language != oldWidget.language || view != oldWidget.view;
}

extension AppScopeContext on BuildContext {
  MaalemApi get api => AppScope.of(this).api;
  Session get session => AppScope.of(this).session;
  LanguageController get language => AppScope.of(this).language;
  ViewController get view => AppScope.of(this).view;
}
