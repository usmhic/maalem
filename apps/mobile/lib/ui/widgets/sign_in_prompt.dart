import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import 'common.dart';

/// Shown in a tab when the visitor is not signed in.
class SignInPrompt extends StatelessWidget {
  const SignInPrompt({super.key, required this.message, required this.next, this.icon = Icons.lock_outline});

  final String message;
  final String next;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return EmptyState(
      icon: icon,
      message: message,
      action: Column(
        children: [
          FilledButton(
            onPressed: () => context.push('/login?next=${Uri.encodeComponent(next)}'),
            child: Text(l.authLogin),
          ),
          TextButton(
            onPressed: () => context.push('/register?next=${Uri.encodeComponent(next)}'),
            child: Text(l.authRegister),
          ),
        ],
      ),
    );
  }
}
