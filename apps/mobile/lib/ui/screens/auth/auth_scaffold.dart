import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';

/// Where to go after signing in: the `next` path when it is one of ours.
String destinationAfterSignIn(String? next) =>
    next != null && next.startsWith('/') && !next.startsWith('//') ? next : '/';

/// The logo, a title and a form in the middle, as narrow as a phone on every screen.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Image.asset('assets/brand/icon.png', height: 64, excludeFromSemantics: true),
                  const SizedBox(height: 12),
                  Text(
                    l.appName,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.primary),
                  ),
                  const SizedBox(height: 8),
                  Text(title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 24),
                  child,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Takes the place of a button's label while it works.
class BusySpinner extends StatelessWidget {
  const BusySpinner({super.key});

  @override
  Widget build(BuildContext context) =>
      const SizedBox.square(dimension: 18, child: CircularProgressIndicator.adaptive(strokeWidth: 2));
}
