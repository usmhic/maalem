import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../api/models.dart';
import '../../../format.dart';
import '../../../state/scope.dart';
import '../../l10n.dart';
import '../../widgets/common.dart';
import 'booking_sections.dart';
import 'booking_sheets.dart';

/// One booking, seen by its customer or (with [asProvider]) by its professional.
///
/// The buttons come from the API's `actions` list, so the app never offers an
/// action the server would refuse.
class BookingDetailScreen extends StatefulWidget {
  const BookingDetailScreen({super.key, required this.reference, this.asProvider = false});

  final String reference;
  final bool asProvider;

  @override
  State<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends State<BookingDetailScreen> with WidgetsBindingObserver {
  late Future<BookingDetail> _booking;
  bool _awaitingPayment = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _booking = _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from the payment page: show the new status.
    if (state == AppLifecycleState.resumed && _awaitingPayment) {
      _awaitingPayment = false;
      _reload();
    }
  }

  Future<BookingDetail> _load() => context.api.booking(widget.reference, asProvider: widget.asProvider);

  void _reload() => setState(() {
    _booking = _load();
  });

  Future<void> _act(Future<void> Function() action, {String? success}) async {
    if (await runAction(context, action, success: success)) _reload();
  }

  // --- Customer actions ----------------------------------------------------------

  Future<void> _pay(BookingDetail b) async {
    final l = context.l;
    try {
      final checkout = await context.api.pay(b.reference);
      _awaitingPayment = true;
      final opened = await launchUrl(Uri.parse(checkout.checkoutUrl), mode: LaunchMode.inAppBrowserView);
      if (!opened && mounted) showMessage(context, l.errorsGeneric, error: true);
    } on Exception catch (e) {
      if (mounted) showMessage(context, errorMessage(l, e), error: true);
    }
  }

  Future<void> _cancel(BookingDetail b) async {
    final l = context.l;
    final reason = await promptText(
      context,
      title: l.bookingsCancel,
      message: l.bookingsCancelWarning,
      label: l.bookingsCancelReason,
      confirmLabel: l.bookingsCancel,
    );
    if (reason == null || !mounted) return;
    await _act(() => context.api.cancelBooking(b.reference, reason));
  }

  Future<void> _confirmCompletion(BookingDetail b) async {
    final l = context.l;
    if (!await confirm(context, title: l.bookingsConfirmCompletion, message: l.bookingsConfirmCompletionHint)) return;
    if (mounted) await _act(() => context.api.confirmCompletion(b.reference));
  }

  Future<void> _review(BookingDetail b) async {
    final l = context.l;
    final result = await openSheet<(int, String)>(context, (_) => const ReviewSheet());
    if (result == null || !mounted) return;
    await _act(() => context.api.review(b.reference, result.$1, result.$2), success: l.commonSaved);
  }

  Future<void> _dispute(BookingDetail b) async {
    final result = await openSheet<(String, String)>(context, (_) => DisputeSheet(asProvider: widget.asProvider));
    if (result == null || !mounted) return;
    try {
      final dispute = await context.api.openDispute(b.reference, result.$1, result.$2);
      if (mounted) {
        _reload();
        unawaited(context.push('/disputes/${dispute.id}'));
      }
    } on Exception catch (e) {
      if (mounted) showMessage(context, errorMessage(context.l, e), error: true);
    }
  }

  Future<void> _acceptQuote(Quote q) async {
    final when = await pickDateTime(context, days: 60);
    if (when == null || !mounted) return;
    try {
      final booking = await context.api.acceptQuote(q.id, Fmt.isoInMorocco(when));
      if (mounted) unawaited(context.push('/bookings/${booking.reference}'));
      _reload();
    } on Exception catch (e) {
      if (mounted) showMessage(context, errorMessage(context.l, e), error: true);
    }
  }

  // --- Professional actions ----------------------------------------------------------

  Future<void> _accept(BookingDetail b) async {
    final l = context.l;
    final onQuote = b.totalAmount == null;
    final result = await openSheet<(int?, String)>(context, (_) => AcceptSheet(needsPrice: onQuote));
    if (result == null || !mounted) return;
    await _act(
      () => context.api.proAccept(b.reference, amount: result.$1, note: result.$2),
      success: l.commonSaved,
    );
  }

  Future<void> _decline(BookingDetail b) async {
    final l = context.l;
    final reason = await promptText(
      context,
      title: l.proDecline,
      label: l.proDeclineReason,
      confirmLabel: l.proDecline,
    );
    if (reason == null || !mounted) return;
    await _act(() => context.api.proDecline(b.reference, reason));
  }

  Future<void> _start(BookingDetail b) async {
    final l = context.l;
    if (!await confirm(context, title: l.proStartJob)) return;
    if (mounted) await _act(() => context.api.proStart(b.reference));
  }

  Future<void> _complete(BookingDetail b) async {
    final l = context.l;
    final note = await promptText(
      context,
      title: l.proCompleteJob,
      label: l.proCompleteNote,
      confirmLabel: l.proCompleteJob,
    );
    if (note == null || !mounted) return;
    await _act(() => context.api.proComplete(b.reference, note));
  }

  Future<void> _sendQuote(BookingDetail b) async {
    final l = context.l;
    final result = await openSheet<Map<String, Object>>(context, (_) => const QuoteSheet());
    if (result == null || !mounted) return;
    await _act(
      () => context.api.proQuote(
        b.reference,
        title: result['title']! as String,
        amount: result['amount']! as int,
        description: result['description']! as String,
        durationMinutes: result['duration']! as int,
        validDays: result['valid']! as int,
      ),
      success: l.commonSaved,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.reference)),
      body: AsyncBody(
        future: _booking,
        onRetry: _reload,
        builder: (context, b) => RefreshIndicator.adaptive(
          onRefresh: () async {
            _reload();
            await _booking;
          },
          child: Readable(wide: true, child: _content(b)),
        ),
      ),
    );
  }

  Widget _content(BookingDetail b) {
    final l = context.l;
    return TwoColumns(
      main: [
        BookingHeader(booking: b),
        const SizedBox(height: 16),
        _primaryActions(b),
        BookingContact(booking: b),
        BookingPlace(booking: b),
        if (b.description.isNotEmpty) Section(title: l.bookingsDescription, child: Text(b.description)),
        if (b.providerNote.isNotEmpty) Section(title: l.bookingsProviderNote, child: Text(b.providerNote)),
      ],
      side: [
        BookingTotal(booking: b),
        if (b.quotes.isNotEmpty)
          Section(
            title: l.bookingsQuotes,
            child: Column(
              children: [
                for (final q in b.quotes)
                  QuoteCard(
                    quote: q,
                    forCustomer: b.viewerRole == 'customer',
                    onAccept: () => _acceptQuote(q),
                    onDecline: () => _act(() => context.api.declineQuote(q.id)),
                  ),
              ],
            ),
          ),
        _secondaryActions(b),
        if (b.events.isNotEmpty) BookingHistory(booking: b),
        Text(
          '${l.bookingsReference} · ${b.reference}',
          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12),
        ),
      ],
    );
  }

  /// The main next step, as large buttons near the top.
  Widget _primaryActions(BookingDetail b) {
    final l = context.l;
    final lang = context.lang;
    final buttons = <Widget>[
      if (b.can('pay'))
        FilledButton.icon(
          onPressed: () => _pay(b),
          icon: const Icon(Icons.lock_outline),
          label: Text(l.bookingsPay(Fmt.mad(b.fees.totalAmount ?? b.totalAmount, lang))),
        ),
      if (b.can('accept')) FilledButton(onPressed: () => _accept(b), child: Text(l.proAccept)),
      if (b.can('decline')) OutlinedButton(onPressed: () => _decline(b), child: Text(l.proDecline)),
      if (b.can('start')) FilledButton(onPressed: () => _start(b), child: Text(l.proStartJob)),
      if (b.can('complete')) FilledButton.tonal(onPressed: () => _complete(b), child: Text(l.proCompleteJob)),
      if (b.can('confirm_completion'))
        FilledButton(onPressed: () => _confirmCompletion(b), child: Text(l.bookingsConfirmCompletion)),
      if (b.can('review')) FilledButton.tonal(onPressed: () => _review(b), child: Text(l.bookingsReview)),
      if (b.can('send_quote')) FilledButton.tonal(onPressed: () => _sendQuote(b), child: Text(l.proSendQuote)),
    ];
    if (buttons.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final button in buttons) Padding(padding: const EdgeInsets.only(bottom: 8), child: button)],
      ),
    );
  }

  Widget _secondaryActions(BookingDetail b) {
    final l = context.l;
    final error = Theme.of(context).colorScheme.error;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (b.disputeId != null)
            OutlinedButton.icon(
              onPressed: () => context.push('/disputes/${b.disputeId}'),
              icon: const Icon(Icons.gavel_outlined),
              label: Text(l.bookingsViewDispute),
            ),
          if (b.can('dispute'))
            TextButton.icon(
              onPressed: () => _dispute(b),
              icon: const Icon(Icons.report_outlined),
              label: Text(l.bookingsDispute),
            ),
          if (b.can('cancel'))
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: error),
              onPressed: () => _cancel(b),
              icon: const Icon(Icons.cancel_outlined),
              label: Text(l.bookingsCancel),
            ),
        ],
      ),
    );
  }
}
