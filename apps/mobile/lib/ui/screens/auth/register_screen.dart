import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../api/models.dart';
import '../../../state/scope.dart';
import '../../l10n.dart';
import '../../paths.dart';
import '../../widgets/choice_card.dart';
import '../../widgets/common.dart';
import 'auth_scaffold.dart';

/// A new account. People say whether they look for a professional or are one, and continue there.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, this.next});

  final String? next;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  late bool _isPro = widget.next == onboardingPath;
  List<Place> _cities = const [];
  String? _city;
  bool _busy = false;
  bool _obscure = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_cities.isEmpty) _loadCities();
  }

  Future<void> _loadCities() async {
    try {
      final (cities, settings) = await (context.api.cities(), context.api.settings()).wait;
      if (!mounted) return;
      setState(() {
        _cities = cities;
        _city ??= settings.defaultCity;
      });
    } on ParallelWaitError {
      // The city is a convenience: an account without one works too.
    }
  }

  /// Where they continue: professionals say what they do, customers go back to what they were doing.
  String get _destination {
    if (_isPro) return onboardingPath;
    return destinationAfterSignIn(widget.next == onboardingPath ? null : widget.next);
  }

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final router = GoRouter.of(context);
    try {
      await context.session.register(
        fullName: _name.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
        phone: _phone.text.trim(),
        language: context.language.code,
        city: _city,
      );
      router.go(_destination);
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
      title: l.authRegisterTitle,
      child: Form(
        key: _form,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (isPro, icon, title, text) in [
                (false, Icons.search, l.authRoleCustomer, l.authRoleCustomerText),
                (true, Icons.handyman_outlined, l.authRoleProvider, l.authRoleProviderText),
              ]) ...[
                ChoiceCard(
                  icon: icon,
                  title: title,
                  text: text,
                  selected: _isPro == isPro,
                  onTap: () => setState(() => _isPro = isPro),
                ),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.name],
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(labelText: l.authFullName, prefixIcon: const Icon(Icons.person_outline)),
                validator: (v) => v == null || v.trim().length < 2 ? l.appRequired : null,
              ),
              const SizedBox(height: 12),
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
                controller: _phone,
                keyboardType: TextInputType.phone,
                textDirection: TextDirection.ltr,
                textAlign: numberAlign(context),
                autofillHints: const [AutofillHints.telephoneNumber],
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: '${l.authPhone} (${l.commonOptional})',
                  prefixIcon: const Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: 12),
              if (_cities.isNotEmpty) ...[
                ChoiceField<String>(
                  label: l.authCity,
                  value: _city,
                  options: {for (final c in _cities) c.slug: c.name},
                  onChanged: (city) => _city = city,
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _password,
                obscureText: _obscure,
                autofillHints: const [AutofillHints.newPassword],
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: l.authPassword,
                  helperText: l.authPasswordHint,
                  helperMaxLines: 2,
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    tooltip: _obscure ? l.appShowPassword : l.appHidePassword,
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                  ),
                ),
                validator: (v) => v == null || v.length < 8 ? l.appTooShort : null,
              ),
              const SizedBox(height: 12),
              Text(l.authTerms, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _busy ? null : _submit,
                child: _busy ? const BusySpinner() : Text(l.authRegister),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => context.pushReplacement(loginPath(widget.next)),
                child: Text(l.authHaveAccount),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
