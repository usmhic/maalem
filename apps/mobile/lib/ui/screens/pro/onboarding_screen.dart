import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../api/models.dart';
import '../../../state/scope.dart';
import '../../l10n.dart';
import '../../widgets/common.dart';
import 'profile_form.dart';

/// "Become a professional", in a minute: a name, a trade and a city. Prices, hours and pictures come
/// next, from the dashboard, while the team reviews the profile.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final _draft = ProfileDraft.starting(name: context.session.user?.fullName ?? '', language: context.lang);
  late Future<(List<Category>, List<Place>)> _options;
  List<Place> _cities = const [];
  String? _city;
  bool _busy = false;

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
    final router = GoRouter.of(context);
    final ok = await runAction(context, () async {
      await context.api.createProfile({..._draft.toJson(), 'city': _city});
      // The new role brings the professionals' version of the app.
      await session.refresh();
    });
    if (ok) router.go('/pro');
    if (mounted) setState(() => _busy = false);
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
              const _Steps(),
              const SizedBox(height: 20),
              TextField(
                controller: _draft.displayName,
                textCapitalization: TextCapitalization.words,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(labelText: l.proDisplayName),
              ),
              const SizedBox(height: 12),
              ChoiceField<String>(
                label: l.proCity,
                value: _city,
                options: {for (final c in _cities) c.slug: c.name},
                onChanged: _chooseCity,
              ),
              const SizedBox(height: 20),
              TradeFields(
                draft: _draft,
                categories: options.$1,
                districts: options.$2,
                onChanged: () => setState(() {}),
              ),
              TextField(
                controller: _draft.headline,
                maxLength: 160,
                decoration: InputDecoration(
                  labelText: '${l.proHeadline} (${l.commonOptional})',
                  hintText: l.proHeadlineExample,
                ),
              ),
              const SizedBox(height: 8),
              FilledButton(onPressed: _busy || !_draft.isValid ? null : _submit, child: Text(l.proCreate)),
            ],
          ),
        ),
      ),
    );
  }
}

/// What happens from here to the first request, with the step of this screen lit up.
class _Steps extends StatelessWidget {
  const _Steps();

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final scheme = Theme.of(context).colorScheme;
    return CardGrid(
      builder: (_) => [
        for (final (i, (title, text)) in [
          (l.proStep1, l.proStep1Text),
          (l.proStep2, l.proStep2Text),
          (l.proStep3, l.proStep3Text),
        ].indexed)
          MergeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: i == 0 ? scheme.primary : scheme.primaryContainer,
                  foregroundColor: i == 0 ? scheme.onPrimary : scheme.onPrimaryContainer,
                  child: Text('${i + 1}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text(text, style: TextStyle(color: scheme.onSurfaceVariant)),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
