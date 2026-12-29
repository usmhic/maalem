import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../api/models.dart';
import '../../../format.dart';
import '../../../state/scope.dart';
import '../../../theme.dart';
import '../../l10n.dart';
import '../../layout.dart';
import '../../tabs.dart';
import '../../widgets/common.dart';
import '../../widgets/when_shown.dart';
import 'setup_steps.dart';

/// The professionals' first tab: where their profile stands, what is left to set up, and their figures.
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
    setState(() {
      _dashboard = next;
    });
    await next;
  }

  Future<void> _open(String path) async {
    await context.open(path);
    if (mounted) await _reload();
  }

  Future<void> _sendAgain() async {
    if (await runAction(context, context.api.submitProfile, success: context.l.commonSaved)) await _reload();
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
          IconButton(
            tooltip: l.navNotifications,
            onPressed: () => context.push('/notifications'),
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
      body: WhenShown(
        onShown: _reload,
        child: AsyncBody(
          future: _dashboard,
          onRetry: _reload,
          keep: true,
          builder: (context, d) => RefreshIndicator.adaptive(
            onRefresh: _reload,
            child: Readable(child: _content(d)),
          ),
        ),
      ),
    );
  }

  Widget _content(Dashboard d) {
    final l = context.l;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        if (d.status != 'approved') ...[
          _Standing(status: d.status, onCorrect: () => _open('/pro/profile'), onSendAgain: _sendAgain),
          const SizedBox(height: 12),
        ],
        if (d.checklist.containsValue(false)) ...[
          SetupSteps(checklist: d.checklist, onOpen: _open),
          const SizedBox(height: 12),
        ],
        _Figures(dashboard: d, onOpen: _open),
        const SizedBox(height: 20),
        Section(
          title: l.navPro,
          child: Panel(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (label, icon, path) in [
                  (l.proServices, Icons.design_services_outlined, '/pro/services'),
                  (l.proAvailability, Icons.schedule_outlined, '/pro/availability'),
                  (l.proProfile, Icons.badge_outlined, '/pro/profile'),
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
}

/// Where a profile that is not online stands, and what to do about it.
class _Standing extends StatelessWidget {
  const _Standing({required this.status, required this.onCorrect, required this.onSendAgain});

  final String status;
  final VoidCallback onCorrect;
  final VoidCallback onSendAgain;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final tone = status == 'pending' ? context.tones.waiting : context.tones.problem;
    return Panel(
      color: tone.background,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(providerStatusMessage(l, status), style: TextStyle(color: tone.foreground)),
          if (status == 'rejected') ...[
            const SizedBox(height: 12),
            FilledButton(onPressed: onCorrect, child: Text(l.proCorrectProfile)),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: onSendAgain, child: Text(l.proSendAgain)),
          ],
        ],
      ),
    );
  }
}

/// The numbers that matter, each leading to what it counts.
class _Figures extends StatelessWidget {
  const _Figures({required this.dashboard, required this.onOpen});

  final Dashboard dashboard;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final d = dashboard;
    final rating = d.ratingCount == 0 ? '–' : '${d.ratingAvg.toStringAsFixed(1)} (${d.ratingCount})';
    final figures = [
      (l.proPendingRequests, '${d.pendingRequests}', Icons.mark_email_unread_outlined, '/pro/bookings'),
      (l.proAwaitingPayment, '${d.awaitingPayment}', Icons.hourglass_bottom, '/pro/bookings'),
      (l.proUpcoming, '${d.upcoming}', Icons.event_outlined, '/pro/bookings'),
      (l.proCompleted, '${d.completed}', Icons.task_alt, '/pro/bookings'),
      if (d.openDisputes > 0) (l.proOpenDisputes, '${d.openDisputes}', Icons.gavel_outlined, '/pro/bookings'),
      (l.proAvailable, Fmt.mad(d.available, context.lang), Icons.account_balance_wallet_outlined, '/pro/earnings'),
      (l.proAreaRating, rating, Icons.star_rounded, '/pro/reviews'),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth > 560 ? 3 : 2;
        final width = (constraints.maxWidth - Layout.gap * (columns - 1)) / columns;
        return Wrap(
          spacing: Layout.gap,
          runSpacing: Layout.gap,
          children: [
            for (final (label, value, icon, path) in figures)
              SizedBox(
                width: width,
                child: _Figure(
                  label: label,
                  value: value,
                  icon: icon,
                  highlight: label == l.proPendingRequests && d.pendingRequests > 0,
                  onTap: () => onOpen(path),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    required this.highlight,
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
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              Text(label, maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}
