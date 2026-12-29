import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../state/scope.dart';
import '../../l10n.dart';
import '../../paths.dart';
import '../../widgets/common.dart';
import 'auth_scaffold.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.next});

  final String? next;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final router = GoRouter.of(context);
    try {
      await context.session.login(_email.text.trim(), _password.text);
      router.go(destinationAfterSignIn(widget.next));
    } on Exception catch (e) {
      if (mounted) showMessage(context, errorMessage(context.l, e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return AuthScaffold(
      title: l.authLoginTitle,
      child: Form(
        key: _form,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(labelText: l.authEmail, prefixIcon: const Icon(Icons.mail_outline)),
                validator: (v) => v == null || !v.contains('@') ? l.appRequired : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _password,
                obscureText: _obscure,
                autofillHints: const [AutofillHints.password],
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: l.authPassword,
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    tooltip: _obscure ? l.appShowPassword : l.appHidePassword,
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                  ),
                ),
                validator: (v) => v == null || v.isEmpty ? l.appRequired : null,
              ),
              const SizedBox(height: 20),
              FilledButton(onPressed: _busy ? null : _submit, child: _busy ? const BusySpinner() : Text(l.authLogin)),
              const SizedBox(height: 8),
              TextButton(onPressed: () => context.push('/forgot-password'), child: Text(l.authForgot)),
              TextButton(
                onPressed: () => context.pushReplacement(registerPath(widget.next)),
                child: Text(l.authNoAccount),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
