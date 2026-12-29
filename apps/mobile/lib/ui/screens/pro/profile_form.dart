import 'package:material_ui/material_ui.dart';

import '../../../api/models.dart';
import '../../../format.dart';
import '../../l10n.dart';
import '../../widgets/common.dart';

/// The editable values of a professional profile, shared by onboarding and the profile screen.
class ProfileDraft {
  /// A first profile: the essentials, the rest comes later.
  factory ProfileDraft.starting({required String name, required String language}) => ProfileDraft()
    ..displayName.text = name
    ..languages.add(language);

  ProfileDraft({ProviderDetail? from})
    : displayName = TextEditingController(text: from?.displayName),
      headline = TextEditingController(text: from?.headline),
      bio = TextEditingController(text: from?.bio),
      years = TextEditingController(text: '${from?.yearsExperience ?? 0}'),
      consultationPrice = TextEditingController(text: Fmt.madInput(from?.consultationPrice ?? 0)),
      consultationDuration = TextEditingController(text: '${from?.consultationDurationMinutes ?? 30}'),
      categories = {...?from?.categories.map((c) => c.slug)},
      districts = {...?from?.districts.map((d) => d.slug)},
      languages = {...?from?.languages},
      acceptsConsultations = from?.acceptsConsultations ?? false,
      consultationMode = from?.consultationMode.isNotEmpty == true ? from!.consultationMode : 'on_site';

  final TextEditingController displayName;
  final TextEditingController headline;
  final TextEditingController bio;
  final TextEditingController years;
  final TextEditingController consultationPrice;
  final TextEditingController consultationDuration;
  final Set<String> categories;

  /// Empty means the whole city.
  final Set<String> districts;
  final Set<String> languages;
  bool acceptsConsultations;
  String consultationMode;

  bool get isValid => displayName.text.trim().length >= 2 && categories.isNotEmpty && languages.isNotEmpty;

  Map<String, Object?> toJson() => {
    'display_name': displayName.text.trim(),
    'headline': headline.text.trim(),
    'bio': bio.text.trim(),
    'categories': categories.toList(),
    'districts': districts.toList(),
    'years_experience': int.tryParse(years.text) ?? 0,
    'languages': languages.toList(),
    'accepts_consultations': acceptsConsultations,
    'consultation_price': Fmt.parseMad(consultationPrice.text) ?? 0,
    'consultation_mode': consultationMode,
    'consultation_duration_minutes': int.tryParse(consultationDuration.text) ?? 30,
  };

  void dispose() {
    for (final c in [displayName, headline, bio, years, consultationPrice, consultationDuration]) {
      c.dispose();
    }
  }
}

void _toggle(Set<String> set, String value, bool selected, VoidCallback onChanged) {
  selected ? set.add(value) : set.remove(value);
  onChanged();
}

/// What a professional does and where: trades, and the districts of their city.
class TradeFields extends StatelessWidget {
  const TradeFields({
    super.key,
    required this.draft,
    required this.categories,
    required this.districts,
    required this.onChanged,
  });

  final ProfileDraft draft;
  final List<Category> categories;
  final List<Place> districts;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final d = draft;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Section(
          title: l.proCategories,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in categories)
                FilterChip(
                  avatar: Icon(categoryIcon(c.icon), size: 18),
                  label: Text(c.name),
                  selected: d.categories.contains(c.slug),
                  onSelected: (s) => _toggle(d.categories, c.slug, s, onChanged),
                ),
            ],
          ),
        ),
        Section(
          title: l.proDistricts,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.proDistrictsHint, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final p in districts)
                    FilterChip(
                      label: Text(p.name),
                      selected: d.districts.contains(p.slug),
                      onSelected: (s) => _toggle(d.districts, p.slug, s, onChanged),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Form fields for a [ProfileDraft]. Calls [onChanged] after every edit.
class ProfileFields extends StatelessWidget {
  const ProfileFields({
    super.key,
    required this.draft,
    required this.categories,
    required this.districts,
    required this.onChanged,
  });

  final ProfileDraft draft;
  final List<Category> categories;
  final List<Place> districts;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final d = draft;
    const gap = SizedBox(height: 12);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: d.displayName,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => onChanged(),
          decoration: InputDecoration(labelText: l.proDisplayName),
        ),
        gap,
        TextField(
          controller: d.headline,
          textInputAction: TextInputAction.next,
          maxLength: 160,
          decoration: InputDecoration(labelText: l.proHeadline),
        ),
        TextField(
          controller: d.bio,
          minLines: 3,
          maxLines: 8,
          maxLength: 3000,
          decoration: InputDecoration(labelText: l.proBio),
        ),
        TextField(
          controller: d.years,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: l.proYears),
        ),
        gap,
        TradeFields(draft: d, categories: categories, districts: districts, onChanged: onChanged),
        Section(
          title: l.proLanguages,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final code in const ['ar', 'fr', 'zgh', 'es', 'en'])
                FilterChip(
                  label: Text(languageName(l, code)),
                  selected: d.languages.contains(code),
                  onSelected: (s) => _toggle(d.languages, code, s, onChanged),
                ),
            ],
          ),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          value: d.acceptsConsultations,
          onChanged: (v) {
            d.acceptsConsultations = v;
            onChanged();
          },
          title: Text(l.proAcceptsConsultations),
        ),
        if (d.acceptsConsultations) ...[
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: d.consultationPrice,
                  textInputAction: TextInputAction.next,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: l.proConsultationPrice, suffixText: 'MAD'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: d.consultationDuration,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: l.proConsultationDuration, suffixText: l.proAreaMinutesShort),
                ),
              ),
            ],
          ),
          gap,
          Text(l.proConsultationMode),
          const SizedBox(height: 6),
          Segments<String>(
            options: {'on_site': l.bookOnSite, 'remote': l.bookRemote, 'both': l.proBoth},
            value: d.consultationMode,
            onChanged: (v) {
              d.consultationMode = v;
              onChanged();
            },
          ),
        ],
      ],
    );
  }
}
