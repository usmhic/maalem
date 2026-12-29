import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../api/models.dart';
import '../../../format.dart';
import '../../../state/scope.dart';
import '../../../theme.dart';
import '../../l10n.dart';
import '../../layout.dart';
import '../../widgets/common.dart';

/// Balances, payout requests and the earning of each job.
class EarningsScreen extends StatefulWidget {
  const EarningsScreen({super.key});

  @override
  State<EarningsScreen> createState() => _EarningsScreenState();
}

typedef _EarningsData = (EarningsSummary, AppSettings, Paged<Earning>, Paged<Payout>);

class _EarningsScreenState extends State<EarningsScreen> {
  late Future<_EarningsData> _data;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data = _load();
  }

  Future<_EarningsData> _load() async {
    final api = context.api;
    final results = await Future.wait<Object>([api.earningsSummary(), api.settings(), api.earnings(), api.payouts()]);
    return (
      results[0] as EarningsSummary,
      results[1] as AppSettings,
      results[2] as Paged<Earning>,
      results[3] as Paged<Payout>,
    );
  }

  Future<void> _reload() async {
    final next = _load();
    setState(() {
      _data = next;
    });
    await next;
  }

  Future<void> _requestPayout(EarningsSummary summary) async {
    final l = context.l;
    final ok = await confirm(
      context,
      title: l.proRequestPayout,
      message: Fmt.mad(summary.available, context.lang),
      confirmLabel: l.proRequestPayout,
    );
    if (!ok || !mounted) return;
    if (await runAction(context, context.api.requestPayout, success: l.proAreaPayoutRequested)) await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.proEarnings)),
      body: AsyncBody(
        future: _data,
        onRetry: _reload,
        builder: (context, data) => RefreshIndicator.adaptive(
          onRefresh: _reload,
          child: Readable(child: _content(data)),
        ),
      ),
    );
  }

  Widget _content(_EarningsData data) {
    final l = context.l;
    final lang = context.lang;
    final (summary, settings, earnings, payouts) = data;
    final canRequest = summary.payoutAccountReady && summary.available >= settings.payoutMinimumAmount;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Panel(
          color: Brand.blue700,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.proAvailable, style: const TextStyle(color: Colors.white70)),
              Text(
                Fmt.mad(summary.available, lang),
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Brand.blue900,
                  disabledBackgroundColor: Colors.white24,
                  disabledForegroundColor: Colors.white,
                ),
                onPressed: canRequest ? () => _requestPayout(summary) : null,
                child: Text(l.proRequestPayout),
              ),
              const SizedBox(height: 6),
              Text(
                summary.payoutAccountReady
                    ? l.proPayoutMin(Fmt.mad(settings.payoutMinimumAmount, lang))
                    : l.proAreaPayoutAccountMissing,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              if (!summary.payoutAccountReady)
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: Colors.white, padding: EdgeInsets.zero),
                  onPressed: () => context.push('/pro/profile'),
                  child: Text(l.proPayoutAccount),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Layout.gap,
            children: [
              for (final (label, amount) in [
                (l.proHeld, summary.held),
                (l.proPayoutPending, summary.payoutPending),
                (l.proPaidOut, summary.paidOut),
              ])
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label, style: TextStyle(color: muted, fontSize: 12), maxLines: 2),
                          FittedBox(
                            child: Text(Fmt.mad(amount, lang), style: const TextStyle(fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Section(
          title: l.proPayouts,
          child: payouts.items.isEmpty
              ? Text(l.proAreaNoPayouts, style: TextStyle(color: muted))
              : Column(
                  children: [
                    for (final p in payouts.items)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(Fmt.mad(p.amount, lang), style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text('${p.reference} · ${Fmt.date(p.createdAt, lang)}'),
                        trailing: Text(payoutStatusLabel(l, p.status)),
                      ),
                  ],
                ),
        ),
        Section(
          title: l.proEarningsList,
          child: earnings.items.isEmpty
              ? Text(l.proAreaNoEarnings, style: TextStyle(color: muted))
              : Column(
                  children: [
                    for (final e in earnings.items)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        onTap: () => context.push('/pro/bookings/${e.bookingReference}'),
                        title: Text(e.bookingTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text(
                          '${l.proAreaGross} ${Fmt.mad(e.grossAmount, lang)} · ${l.proCommission} ${Fmt.mad(e.commission, lang)}\n'
                          '${earningStatusLabel(l, e.status)} · ${Fmt.date(e.createdAt, lang)}',
                        ),
                        isThreeLine: true,
                        trailing: Text(Fmt.mad(e.amount, lang), style: const TextStyle(fontWeight: FontWeight.w700)),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
