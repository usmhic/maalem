import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../api/models.dart';
import '../../format.dart';
import '../../state/scope.dart';
import '../../theme.dart';
import '../l10n.dart';
import '../widgets/common.dart';
import '../widgets/review_tile.dart';

/// A professional's public profile: services and prices, portfolio, reviews, and buttons to
/// book or send a message.
class ProviderScreen extends StatefulWidget {
  const ProviderScreen({super.key, required this.slug});

  final String slug;

  @override
  State<ProviderScreen> createState() => _ProviderScreenState();
}

class _ProviderScreenState extends State<ProviderScreen> {
  late Future<(ProviderDetail, Paged<Review>)> _data;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data = _load();
  }

  Future<(ProviderDetail, Paged<Review>)> _load() async {
    final api = context.api;
    final results = await Future.wait([api.provider(widget.slug), api.providerReviews(widget.slug)]);
    return (results[0] as ProviderDetail, results[1] as Paged<Review>);
  }

  Future<void> _message(ProviderDetail p) async {
    final l = context.l;
    if (!context.session.isSignedIn) {
      unawaited(context.push('/login?next=${Uri.encodeComponent('/pros/${p.slug}')}'));
      return;
    }
    final body = await promptText(
      context,
      title: l.providerMessage,
      hint: l.providerMessagePlaceholder,
      confirmLabel: l.commonSend,
      required: true,
    );
    if (body == null || !mounted) return;
    try {
      final conversation = await context.api.startConversation(p.slug, body);
      if (mounted) unawaited(context.push('/messages/${conversation.id}'));
    } on Exception catch (e) {
      if (mounted) showMessage(context, errorMessage(l, e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(),
      body: AsyncBody(
        future: _data,
        onRetry: () => setState(() {
          _data = _load();
        }),
        builder: (context, data) {
          final (p, reviews) = data;
          final lang = context.lang;
          final muted = Theme.of(context).colorScheme.onSurfaceVariant;
          return Readable(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              children: [
                _Header(provider: p, onMessage: () => _message(p)),
                const SizedBox(height: 20),
                if (p.bio.isNotEmpty)
                  Section(
                    title: l.providerAbout,
                    child: Text(p.bio, textDirection: contentDirection(p.bio)),
                  ),
                Section(
                  title: l.providerServices,
                  child: Column(
                    children: [
                      for (final s in p.services)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _ServiceCard(service: s, slug: p.slug),
                        ),
                      if (p.services.isEmpty) Text(l.proAreaNoServices, style: TextStyle(color: muted)),
                    ],
                  ),
                ),
                if (p.acceptsConsultations)
                  Section(
                    title: l.kindConsultation,
                    child: Panel(
                      color: Brand.blue50,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.providerConsultationPrice(
                              p.consultationPrice == 0 ? l.commonFree : Fmt.mad(p.consultationPrice, lang),
                            ),
                            style: const TextStyle(fontWeight: FontWeight.w700, color: Brand.ink900),
                          ),
                          const SizedBox(height: 4),
                          Text(l.providerConsultationHint, style: const TextStyle(color: Brand.ink700)),
                          const SizedBox(height: 10),
                          OutlinedButton(
                            onPressed: () => context.push('/pros/${p.slug}/book?kind=consultation'),
                            child: Text(l.providerConsult),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (p.portfolio.isNotEmpty)
                  Section(
                    title: l.providerPortfolio,
                    child: SizedBox(
                      height: 140,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: p.portfolio.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, i) {
                          final item = p.portfolio[i];
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: item.imageUrl == null
                                  ? const ColoredBox(color: Brand.gray200)
                                  : Image.network(
                                      item.imageUrl!,
                                      fit: BoxFit.cover,
                                      semanticLabel: item.caption,
                                      errorBuilder: (_, _, _) => const ColoredBox(color: Brand.gray200),
                                    ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                Section(
                  title: l.providerHours,
                  child: _Hours(rules: p.availability),
                ),
                Section(
                  title: l.providerDistricts,
                  child: Text(p.districts.isEmpty ? l.providerWholeCity : p.districts.map((d) => d.name).join(' · ')),
                ),
                if (p.languages.isNotEmpty)
                  Section(
                    title: l.providerLanguages,
                    child: Text(p.languages.map((c) => languageName(l, c)).join(' · ')),
                  ),
                Section(
                  title: '${l.providerReviews} (${reviews.count})',
                  child: reviews.items.isEmpty
                      ? Text(l.providerNoReviews, style: TextStyle(color: muted))
                      : Column(children: [for (final r in reviews.items) ReviewTile(review: r)]),
                ),
                Text(l.providerMemberSince(Fmt.date(p.memberSince, lang)), style: TextStyle(color: muted)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.provider, required this.onMessage});

  final ProviderDetail provider;
  final VoidCallback onMessage;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final p = provider;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Avatar(name: p.displayName, url: p.avatarUrl, radius: 36),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.displayName, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                  if (p.headline.isNotEmpty) Text(p.headline, textDirection: contentDirection(p.headline)),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (p.isVerified)
                        Pill(
                          label: l.commonVerified,
                          icon: Icons.verified_rounded,
                          background: Brand.blue100,
                          foreground: Brand.blue700,
                        ),
                      if (p.ratingCount > 0)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Stars(rating: p.ratingAvg),
                            const SizedBox(width: 4),
                            Text('${p.ratingAvg.toStringAsFixed(1)} (${p.ratingCount})'),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          [
            l.commonJobs(p.completedJobs),
            if (p.yearsExperience > 0) l.commonYears(p.yearsExperience),
            p.city.name,
          ].join(' · '),
          style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: onMessage,
          icon: const Icon(Icons.chat_bubble_outline),
          label: Text(l.providerMessage),
        ),
      ],
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.service, required this.slug});

  final Service service;
  final String slug;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final s = service;
    final price = s.pricingUnit == 'on_quote' || s.priceAmount == null
        ? l.unitsOnQuote
        : '${Fmt.mad(s.priceAmount, context.lang)} ${s.pricingUnit == 'fixed' ? '' : unitLabel(l, s.pricingUnit)}'
              .trim();
    return Panel(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.title,
                  textDirection: contentDirection(s.title),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                if (s.description.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(s.description, maxLines: 3, overflow: TextOverflow.ellipsis),
                  ),
                const SizedBox(height: 4),
                Text(
                  '$price · ${l.commonMinutes(s.durationMinutes)}',
                  style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(onPressed: () => context.push('/pros/$slug/book?service=${s.id}'), child: Text(l.providerBook)),
        ],
      ),
    );
  }
}

class _Hours extends StatelessWidget {
  const _Hours({required this.rules});

  final List<AvailabilityRule> rules;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Panel(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Column(
        children: [
          for (var day = 0; day < 7; day++)
            InfoRow(weekdayLabel(l, day), () {
              final periods = rules.where((r) => r.weekday == day).map((r) => '${r.startTime}–${r.endTime}');
              return periods.isEmpty ? l.providerClosed : periods.join(', ');
            }()),
        ],
      ),
    );
  }
}
