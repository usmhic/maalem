import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../api/models.dart';
import '../../../state/scope.dart';
import '../../../theme.dart';
import '../../l10n.dart';
import '../../widgets/common.dart';

/// The professional area's home: figures, profile checklist and shortcuts.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<Dashboard> _dashboard;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _dashboard = context.api.dashboard();
  }

  Future<void> _reload() async {
    final next = context.api.dashboard();
    setState(() => _dashboard = next);
    await next;
  }

  Future<void> _open(String path) async {
    await context.push(path);
    if (mounted) await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final slug = context.session.user?.providerSlug;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.proDashboard),
        actions: [
          if (slug != null)
            IconButton(
              tooltip: l.proAreaViewPublic,
              onPressed: () => context.push('/pros/$slug'),
              icon: const Icon(Icons.storefront_outlined),
            ),
        ],
      ),
      body: AsyncBody(
        future: _dashboard,
        onRetry: _reload,
        builder: (context, d) => RefreshIndicator.adaptive(
          onRefresh: _reload,
          child: Readable(child: _content(d)),
        ),
      ),
    );
  }

  Widget _content(Dashboard d) {
    final l = context.l;
    final approved = d.status == 'approved';
    final missing = d.checklist.entries.where((e) => !e.value).map((e) => e.key).toList();
    final stats = [
      (l.proPendingRequests, d.pendingRequests, Icons.mark_email_unread_outlined, '/pro/bookings'),
      (l.proAwaitingPayment, d.awaitingPayment, Icons.hourglass_bottom, '/pro/bookings'),
      (l.proUpcoming, d.upcoming, Icons.event_outlined, '/pro/bookings'),
      (l.proCompleted, d.completed, Icons.task_alt, '/pro/bookings'),
      (l.proOpenDisputes, d.openDisputes, Icons.gavel_outlined, '/pro/bookings'),
      (l.proAreaRating, null, Icons.star_rounded, '/pro/reviews'),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        if (!approved)
          Panel(
            color: (d.status == 'pending' ? context.tones.waiting : context.tones.problem).background,
            padding: const EdgeInsets.all(12),
            child: Text(
              providerStatusMessage(l, d.status),
              style: TextStyle(
                color: (d.status == 'pending' ? context.tones.waiting : context.tones.problem).foreground,
              ),
            ),
          ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth > 560 ? 3 : 2;
            final width = (constraints.maxWidth - 10 * (columns - 1)) / columns;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final (label, value, icon, path) in stats)
                  SizedBox(
                    width: width,
                    child: _Stat(
                      label: label,
                      value:
                          value?.toString() ??
                          (d.ratingCount == 0 ? '–' : '${d.ratingAvg.toStringAsFixed(1)} (${d.ratingCount})'),
                      icon: icon,
                      highlight: path == '/pro/bookings' && label == l.proPendingRequests && (value ?? 0) > 0,
                      onTap: () => _open(path),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        if (missing.isNotEmpty)
          Section(
            title: l.proChecklist,
            child: Panel(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final item in d.checklist.entries)
                    ListTile(
                      leading: Icon(
                        item.value ? Icons.check_circle : Icons.radio_button_unchecked,
                        color: item.value
                            ? context.tones.done.foreground
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      title: Text(_checklistLabel(item.key)),
                      trailing: item.value ? null : const Icon(Icons.chevron_right),
                      onTap: item.value ? null : () => context.push(_checklistPath(item.key)),
                    ),
                ],
              ),
            ),
          ),
        Section(
          title: l.navPro,
          child: Panel(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (label, icon, path) in [
                  (l.proBookings, Icons.event_note_outlined, '/pro/bookings'),
                  (l.proServices, Icons.design_services_outlined, '/pro/services'),
                  (l.proAvailability, Icons.schedule_outlined, '/pro/availability'),
                  (l.proProfile, Icons.badge_outlined, '/pro/profile'),
                  (l.proEarnings, Icons.account_balance_wallet_outlined, '/pro/earnings'),
                  (l.proReviews, Icons.reviews_outlined, '/pro/reviews'),
                ]) ...[
                  ListTile(
                    leading: Icon(icon),
                    title: Text(label),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _open(path),
                  ),
                  if (path != '/pro/reviews') const Divider(height: 1),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _checklistLabel(String key) {
    final l = context.l;
    return switch (key) {
      'bio' => l.proCheckBio,
      'avatar' => l.proCheckAvatar,
      'services' => l.proCheckServices,
      'availability' => l.proCheckAvailability,
      'portfolio' => l.proCheckPortfolio,
      'payout_account' => l.proCheckPayoutAccount,
      _ => key,
    };
  }

  /// The screen where the professional completes a checklist item.
  String _checklistPath(String key) => switch (key) {
    'services' => '/pro/services',
    'availability' => '/pro/availability',
    _ => '/pro/profile',
  };
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    this.highlight = false,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: highlight ? scheme.primaryContainer : null,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: scheme.primary),
              const SizedBox(height: 8),
              Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
              Text(label, maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}
