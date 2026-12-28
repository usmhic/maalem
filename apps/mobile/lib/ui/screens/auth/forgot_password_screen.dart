import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../state/scope.dart';
import '../../l10n.dart';
import '../../widgets/common.dart';
import 'auth_scaffold.dart';

/// Asks for an email with a link to choose a new password, which opens in the browser.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _busy = false;
  String? _sentTo;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final email = _email.text.trim();
    try {
      await context.api.forgotPassword(email);
      if (mounted) setState(() => _sentTo = email);
    } on Exception catch (e) {
      if (mounted) showMessage(context, errorMessage(context.l, e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final sentTo = _sentTo;
    return AuthScaffold(
      title: l.authForgotTitle,
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (sentTo != null) ...[
              Text(l.authLinkSent(sentTo), textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(l.authLinkSentHint, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
            ] else ...[
              Text(l.authForgotIntro),
              const SizedBox(height: 16),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(labelText: l.authEmail, prefixIcon: const Icon(Icons.mail_outline)),
                validator: (v) => v == null || !v.contains('@') ? l.appRequired : null,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _busy ? null : _submit,
                child: _busy ? const BusySpinner() : Text(l.authSendLink),
              ),
            ],
            const SizedBox(height: 8),
            TextButton(onPressed: () => context.go('/login'), child: Text(l.authBackToLogin)),
          ],
        ),
      ),
    );
  }
}
