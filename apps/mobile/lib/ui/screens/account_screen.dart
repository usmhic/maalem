import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../api/models.dart';
import '../../state/language.dart';
import '../../state/scope.dart';
import '../l10n.dart';
import '../widgets/common.dart';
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
                  const Padding(padding: EdgeInsets.all(16), child: _LanguagePicker()),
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
              if (user.isProvider)
                ListTile(
                  leading: const Icon(Icons.work_outline),
                  title: Text(l.navPro),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/pro'),
                )
              else
                ListTile(
                  leading: const Icon(Icons.handyman_outlined),
                  title: Text(l.homeBecomePro),
                  subtitle: Text(l.homeBecomeProText),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/pro/onboarding'),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Section(
          title: l.accountProfile,
          child: _ProfileForm(user: user),
        ),
        Section(title: l.accountLanguage, child: const _LanguagePicker()),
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

class _LanguagePicker extends StatelessWidget {
  const _LanguagePicker();

  Future<void> _set(BuildContext context, String code) async {
    final language = context.language;
    final session = context.session;
    final api = context.api;
    await language.set(code);
    // Notifications and emails follow the saved language too.
    if (session.isSignedIn) {
      try {
        session.update(await api.updateMe(language: code));
      } on Exception {
        // The app language changed; the server copy can catch up later.
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Segments<String>(
      options: {for (final code in LanguageController.supported) code: LanguageController.names[code]!},
      // From the texts on screen, so the choice moves when they change.
      value: context.lang,
      onChanged: (code) => _set(context, code),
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
          decoration: InputDecoration(labelText: l.accountNewPassword, helperText: l.authPasswordHint),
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
