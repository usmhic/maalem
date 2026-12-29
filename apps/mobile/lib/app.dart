import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'api/maalem_api.dart';
import 'routing/router.dart';
import 'state/language.dart';
import 'state/scope.dart';
import 'state/session.dart';
import 'state/view.dart';
import 'theme.dart';
import 'ui/l10n.dart';

/// Root widget: theme, localisation in French, Arabic (right to left), English and Spanish, and routes.
class MaalemApp extends StatefulWidget {
  const MaalemApp({
    super.key,
    required this.api,
    required this.session,
    required this.language,
    required this.view,
    this.router,
  });

  final MaalemApi api;
  final Session session;
  final LanguageController language;
  final ViewController view;

  /// Tests may pass their own router; the app builds one otherwise.
  final GoRouter? router;

  @override
  State<MaalemApp> createState() => _MaalemAppState();
}

class _MaalemAppState extends State<MaalemApp> {
  late final AppLifecycleListener _lifecycle;
  late final GoRouter _router = widget.router ?? buildRouter(widget.session, widget.view);

  @override
  void initState() {
    super.initState();
    widget.api.client.language = widget.language.code;
    widget.language.addListener(_onLanguage);
    // Opened without signal: find the account again when they come back to the app.
    _lifecycle = AppLifecycleListener(onResume: widget.session.resume);
  }

  @override
  void dispose() {
    widget.language.removeListener(_onLanguage);
    _lifecycle.dispose();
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
      view: widget.view,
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
          scrollBehavior: const _Scrolling(),
          builder: (context, child) => widget.session.restored
              // A tap beside a field closes the keyboard: the iPhone's number pad has no key for it.
              ? GestureDetector(
                  onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
                  excludeFromSemantics: true,
                  child: child,
                )
              : const _Splash(),
        ),
      ),
    );
  }
}

/// Scrolling a page puts the keyboard away, on every screen.
class _Scrolling extends MaterialScrollBehavior {
  const _Scrolling();

  @override
  ScrollViewKeyboardDismissBehavior getKeyboardDismissBehavior(BuildContext context) =>
      ScrollViewKeyboardDismissBehavior.onDrag;
}

/// The phone's own start screen, carried on while the session is found.
class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    final brightness = MediaQuery.platformBrightnessOf(context);
    final night = brightness == Brightness.dark ? '_night' : '';
    return ColoredBox(
      color: Brand.ground(brightness),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset('assets/brand/mark$night.png', width: 160, height: 160, excludeFromSemantics: true),
          const Align(
            alignment: Alignment(0, 0.6),
            child: CircularProgressIndicator.adaptive(
              backgroundColor: Colors.white,
              valueColor: AlwaysStoppedAnimation(Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
