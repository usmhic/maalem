import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../api/models.dart';
import '../../state/scope.dart';
import '../../state/view.dart';
import '../l10n.dart';
import '../paths.dart';
import '../widgets/common.dart';
import '../widgets/language_picker.dart';
import '../widgets/sign_in_prompt.dart';

/// Profile, language, password and session settings.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.accountTitle)),
      body: ListenableBuilder(
        listenable: Listenable.merge([context.session, context.language]),
        builder: (context, _) {
          final user = context.session.user;
          if (user == null) {
            return Readable(
              child: ListView(
                children: [
                  SignInPrompt(message: l.appSignInToAccount, next: '/account', icon: Icons.person_outline),
                  const Padding(padding: EdgeInsets.all(16), child: LanguagePicker()),
                ],
              ),
            );
          }
          return Readable(child: _SignedIn(user: user));
        },
      ),
    );
  }
}

class _SignedIn extends StatelessWidget {
  const _SignedIn({required this.user});

  final Me user;

  Future<void> _logout(BuildContext context, {required bool everywhere}) async {
    final l = context.l;
    if (everywhere && !await confirm(context, title: l.accountLogoutAll)) return;
    if (!context.mounted) return;
    await runAction(context, () => context.session.logout(everywhere: everywhere));
  }

  Future<void> _delete(BuildContext context) async {
    final l = context.l;
    final ok = await confirm(
      context,
      title: l.accountDeleteAccount,
      message: l.accountDeleteHint,
      confirmLabel: l.accountDeleteAccount,
      danger: true,
    );
    if (!ok || !context.mounted) return;
    await runAction(context, context.session.deleteAccount);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final error = Theme.of(context).colorScheme.error;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Row(
          children: [
            Avatar(name: user.fullName, radius: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.fullName, style: Theme.of(context).textTheme.titleLarge),
                  Text(user.email, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Panel(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.notifications_outlined),
                title: Text(l.notificationsTitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/notifications'),
              ),
              const Divider(height: 1),
              _OtherSide(user: user),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Section(
          title: l.accountProfile,
          child: _ProfileForm(user: user),
        ),
        Section(title: l.accountLanguage, child: const LanguagePicker()),
        Section(title: l.accountPassword, child: const _PasswordForm()),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _logout(context, everywhere: false),
          icon: const Icon(Icons.logout),
          label: Text(l.navLogout),
        ),
        TextButton(onPressed: () => _logout(context, everywhere: true), child: Text(l.accountLogoutAll)),
        Section(
          title: l.accountDanger,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.accountDeleteHint),
              const SizedBox(height: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: error,
                  side: BorderSide(color: error),
                ),
                onPressed: () => _delete(context),
                child: Text(l.accountDeleteAccount),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The way to the other version of the app: customers become professionals, and professionals look for one.
class _OtherSide extends StatelessWidget {
  const _OtherSide({required this.user});

  final Me user;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final view = context.view;
    final router = GoRouter.of(context);
    final (icon, title, text, go) = switch (view.current) {
      AppView.pro => (
        Icons.search,
        l.navSearch,
        l.appSeeAsCustomerText,
        () async {
          await view.showCustomer();
          router.go('/');
        },
      ),
      _ when user.isProvider => (
        Icons.work_outline,
        l.navPro,
        l.appBackToProText,
        () async {
          await view.showPro();
          router.go('/pro');
        },
      ),
      _ => (
        Icons.handyman_outlined,
        l.homeBecomePro,
        l.homeBecomeProText,
        () async {
          await router.push(onboardingPath);
        },
      ),
    };
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(text),
      trailing: const Icon(Icons.chevron_right),
      onTap: go,
    );
  }
}

class _ProfileForm extends StatefulWidget {
  const _ProfileForm({required this.user});

  final Me user;

  @override
  State<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<_ProfileForm> {
  late final _name = TextEditingController(text: widget.user.fullName);
  late final _phone = TextEditingController(text: widget.user.phone);

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = context.l;
    await runAction(context, () async {
      final me = await context.api.updateMe(fullName: _name.text.trim(), phone: _phone.text.trim());
      if (mounted) context.session.update(me);
    }, success: l.commonSaved);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _name,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: l.accountFullName),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr,
          textAlign: numberAlign(context),
          decoration: InputDecoration(labelText: l.accountPhone),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FilledButton.tonal(onPressed: _save, child: Text(l.commonSave)),
        ),
      ],
    );
  }
}

class _PasswordForm extends StatefulWidget {
  const _PasswordForm();

  @override
  State<_PasswordForm> createState() => _PasswordFormState();
}

class _PasswordFormState extends State<_PasswordForm> {
  final _current = TextEditingController();
  final _next = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = context.l;
    final ok = await runAction(
      context,
      () => context.api.changePassword(_current.text, _next.text),
      success: l.accountPasswordChanged,
    );
    if (ok) {
      _current.clear();
      _next.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _current,
          textInputAction: TextInputAction.next,
          obscureText: true,
          autofillHints: const [AutofillHints.password],
          decoration: InputDecoration(labelText: l.accountCurrentPassword),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _next,
          obscureText: true,
          autofillHints: const [AutofillHints.newPassword],
          decoration: InputDecoration(
            labelText: l.accountNewPassword,
            helperText: l.authPasswordHint,
            helperMaxLines: 2,
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FilledButton.tonal(
            onPressed: _current.text.isEmpty || _next.text.length < 8 ? null : _save,
            child: Text(l.accountChangePassword),
          ),
        ),
      ],
    );
  }
}
