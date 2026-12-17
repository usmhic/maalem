import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../api/models.dart';
import '../../../state/scope.dart';
import '../../l10n.dart';
import '../../widgets/common.dart';
import 'profile_form.dart';

/// "Become a professional": creates the profile, which the team then reviews.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _draft = ProfileDraft();
  late Future<(List<Category>, List<Place>)> _options;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.session.user;
      if (user != null && _draft.displayName.text.isEmpty) {
        setState(() => _draft.displayName.text = user.fullName);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _options = _loadOptions();
  }

  Future<(List<Category>, List<Place>)> _loadOptions() async {
    final api = context.api;
    final settings = await api.settings();
    final results = await Future.wait<Object>([api.categories(), api.districts(settings.defaultCity)]);
    return (results[0] as List<Category>, results[1] as List<Place>);
  }

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    final session = context.session;
    final ok = await runAction(context, () async {
      await context.api.createProfile(_draft.toJson());
      // The new role changes the tabs and redirects to the professional area.
      await session.refresh();
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) context.go('/pro');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.proOnboardingTitle)),
      body: AsyncBody(
        future: _options,
        onRetry: () => setState(() {
          _options = _loadOptions();
        }),
        builder: (context, options) => Readable(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Text(l.proOnboardingIntro),
              const SizedBox(height: 16),
              ProfileFields(
                draft: _draft,
                categories: options.$1,
                districts: options.$2,
                onChanged: () => setState(() {}),
              ),
              const SizedBox(height: 20),
              FilledButton(onPressed: _busy || !_draft.isValid ? null : _submit, child: Text(l.proCreate)),
            ],
          ),
        ),
      ),
    );
  }
}
