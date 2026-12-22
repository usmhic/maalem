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
  List<Place> _cities = const [];
  String? _city;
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

  /// Categories and the districts of the chosen city: the user's city, else the default one.
  Future<(List<Category>, List<Place>)> _loadOptions() async {
    final api = context.api;
    final userCity = context.session.user?.city;
    final results = await Future.wait<Object>([api.categories(), api.cities(), api.settings()]);
    final cities = results[1] as List<Place>;
    final wanted = _city ?? userCity ?? (results[2] as AppSettings).defaultCity;
    final city = cities.any((c) => c.slug == wanted) ? wanted : cities.first.slug;
    final districts = await api.districts(city);
    if (mounted) {
      setState(() {
        _cities = cities;
        _city = city;
      });
    }
    return (results[0] as List<Category>, districts);
  }

  void _chooseCity(String? city) {
    if (city == null || city == _city) return;
    setState(() {
      _city = city;
      _draft.districts.clear(); // Districts belong to the previous city.
      _options = _loadOptions();
    });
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
      await context.api.createProfile({..._draft.toJson(), 'city': _city});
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
              DropdownButtonFormField<String>(
                key: ValueKey(_city),
                initialValue: _city,
                decoration: InputDecoration(labelText: l.proCity),
                items: [for (final c in _cities) DropdownMenuItem(value: c.slug, child: Text(c.name))],
                onChanged: _chooseCity,
              ),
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
