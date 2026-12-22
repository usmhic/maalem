import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'api/maalem_api.dart';
import 'routing/router.dart';
import 'state/language.dart';
import 'state/scope.dart';
import 'state/session.dart';
import 'theme.dart';
import 'ui/l10n.dart';

/// Root widget: theme, localisation in French, Arabic (right to left), English and Spanish, and routes.
class MaalemApp extends StatefulWidget {
  const MaalemApp({super.key, required this.api, required this.session, required this.language, this.router});

  final MaalemApi api;
  final Session session;
  final LanguageController language;

  /// Tests may pass their own router; the app builds one otherwise.
  final GoRouter? router;

  @override
  State<MaalemApp> createState() => _MaalemAppState();
}

class _MaalemAppState extends State<MaalemApp> {
  late final GoRouter _router = widget.router ?? buildRouter(widget.session);

  @override
  void initState() {
    super.initState();
    widget.api.client.language = widget.language.code;
    widget.language.addListener(_onLanguage);
  }

  @override
  void dispose() {
    widget.language.removeListener(_onLanguage);
    super.dispose();
  }

  void _onLanguage() {
    widget.api.client.language = widget.language.code;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      api: widget.api,
      session: widget.session,
      language: widget.language,
      child: ListenableBuilder(
        listenable: widget.session,
        builder: (context, _) => MaterialApp.router(
          onGenerateTitle: (context) => context.l.appName,
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light, arabic: widget.language.isArabic),
          darkTheme: buildTheme(Brightness.dark, arabic: widget.language.isArabic),
          locale: widget.language.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
          routerConfig: _router,
          builder: (context, child) => widget.session.restored ? child! : const _Splash(),
        ),
      ),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Brand.blue700,
      child: Center(child: CircularProgressIndicator(color: Colors.white)),
    );
  }
}
