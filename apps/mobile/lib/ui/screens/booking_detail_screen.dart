import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../api/models.dart';
import '../../format.dart';
import '../../state/scope.dart';
import '../../theme.dart';
import '../l10n.dart';
import '../widgets/common.dart';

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
    final result = await showModalBottomSheet<(int, String)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => const _ReviewSheet(),
    );
    if (result == null || !mounted) return;
    await _act(() => context.api.review(b.reference, result.$1, result.$2), success: l.commonSaved);
  }

  Future<void> _dispute(BookingDetail b) async {
    final result = await showModalBottomSheet<(String, String)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _DisputeSheet(asProvider: widget.asProvider),
    );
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
    final when = await _pickDateTime();
    if (when == null || !mounted) return;
    try {
      final booking = await context.api.acceptQuote(q.id, Fmt.isoInTangier(when));
      if (mounted) unawaited(context.push('/bookings/${booking.reference}'));
      _reload();
    } on Exception catch (e) {
      if (mounted) showMessage(context, errorMessage(context.l, e), error: true);
    }
  }

  Future<DateTime?> _pickDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 60)),
      initialDate: now.add(const Duration(days: 1)),
    );
    if (date == null || !mounted) return null;
    final time = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 9, minute: 0));
    if (time == null) return null;
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  // --- Professional actions ----------------------------------------------------------

  Future<void> _accept(BookingDetail b) async {
    final l = context.l;
    final onQuote = b.totalAmount == null;
    final result = await showModalBottomSheet<(int?, String)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _AcceptSheet(needsPrice: onQuote),
    );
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
    final result = await showModalBottomSheet<Map<String, Object>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => const _QuoteSheet(),
    );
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
        builder: (context, b) => RefreshIndicator(
          onRefresh: () async {
            _reload();
            await _booking;
          },
          child: Readable(child: _content(b)),
        ),
      ),
    );
  }

  Widget _content(BookingDetail b) {
    final l = context.l;
    final lang = context.lang;
    final isProvider = b.viewerRole == 'provider';
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(b.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                  Text(
                    '${b.kind == 'consultation' ? l.kindConsultation : l.kindService} · ${b.category.name}',
                    style: TextStyle(color: muted),
                  ),
                ],
              ),
            ),
            StatusBadge(b.status),
          ],
        ),
        if (b.expiresAt != null && (b.status == 'pending' || b.status == 'awaiting_payment'))
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Pill(
              label: l.bookingsExpiresAt(Fmt.dateTime(b.expiresAt, lang)),
              icon: Icons.hourglass_bottom,
              background: Brand.amber100,
              foreground: Brand.amber600,
            ),
          ),
        const SizedBox(height: 16),
        _primaryActions(b),
        Section(
          title: isProvider ? l.proCustomer : l.bookingsContact,
          child: Panel(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Avatar(name: b.counterpart.name, url: b.counterpart.avatarUrl, radius: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(b.counterpart.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      if (b.counterpart.phone != null && b.counterpart.phone!.isNotEmpty)
                        Text(b.counterpart.phone!, style: TextStyle(color: muted)),
                    ],
                  ),
                ),
                if (b.counterpart.phone != null && b.counterpart.phone!.isNotEmpty)
                  IconButton(
                    tooltip: b.counterpart.phone,
                    onPressed: () => launchUrl(Uri(scheme: 'tel', path: b.counterpart.phone)),
                    icon: const Icon(Icons.call_outlined),
                  ),
                if (b.conversationId != null)
                  IconButton(
                    tooltip: l.navMessages,
                    onPressed: () => context.push('/messages/${b.conversationId}'),
                    icon: const Icon(Icons.chat_bubble_outline),
                  ),
              ],
            ),
          ),
        ),
        Section(
          title: l.bookingsWhen,
          child: Panel(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${Fmt.dateTime(b.scheduledStart, lang)} – ${Fmt.time(b.scheduledEnd, lang)}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  [
                    b.district.name,
                    if (b.addressLine != null && b.addressLine!.isNotEmpty) b.addressLine!,
                    if (b.addressDetails != null && b.addressDetails!.isNotEmpty) b.addressDetails!,
                  ].join(' · '),
                ),
                if (isProvider && b.addressLine == null)
                  Text(l.proAddressHidden, style: TextStyle(color: muted, fontSize: 13)),
                if (b.consultationMode == 'remote') Text(l.bookRemote, style: TextStyle(color: muted)),
              ],
            ),
          ),
        ),
        if (b.description.isNotEmpty) Section(title: l.bookingsDescription, child: Text(b.description)),
        if (b.providerNote.isNotEmpty) Section(title: l.bookingsProviderNote, child: Text(b.providerNote)),
        Section(
          title: l.commonTotal,
          child: Panel(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                if (b.totalAmount == null)
                  InfoRow(l.bookPrice, l.bookOnQuote)
                else ...[
                  InfoRow(l.bookPrice, Fmt.mad(b.fees.baseAmount, lang)),
                  if (!isProvider) InfoRow(l.bookFee, Fmt.mad(b.fees.customerFee, lang)),
                  if (!isProvider) InfoRow(l.commonTotal, Fmt.mad(b.fees.totalAmount, lang), bold: true),
                  if (isProvider && b.providerCommission != null)
                    InfoRow(l.proCommission, '− ${Fmt.mad(b.providerCommission, lang)}'),
                  if (isProvider && b.providerNet != null) InfoRow(l.proNet, Fmt.mad(b.providerNet, lang), bold: true),
                ],
              ],
            ),
          ),
        ),
        if (b.quotes.isNotEmpty)
          Section(
            title: l.bookingsQuotes,
            child: Column(children: [for (final q in b.quotes) _quote(b, q)]),
          ),
        _secondaryActions(b),
        if (b.events.isNotEmpty)
          Section(
            title: l.bookingsHistory,
            child: Column(
              children: [
                for (final e in b.events)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.circle, size: 10),
                    title: Text(statusLabel(l, e.toStatus)),
                    subtitle: e.note.isEmpty ? null : Text(e.note),
                    trailing: Text(Fmt.dateTime(e.createdAt, lang), style: TextStyle(color: muted, fontSize: 12)),
                  ),
              ],
            ),
          ),
        Text('${l.bookingsReference} · ${b.reference}', style: TextStyle(color: muted, fontSize: 12)),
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

  Widget _quote(BookingDetail b, Quote q) {
    final l = context.l;
    final lang = context.lang;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Panel(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.bookingsQuoteFrom(q.title), style: const TextStyle(fontWeight: FontWeight.w700)),
            if (q.description.isNotEmpty) Text(q.description),
            const SizedBox(height: 6),
            InfoRow(l.bookPrice, Fmt.mad(q.amount, lang)),
            if (b.viewerRole == 'customer') ...[
              InfoRow(l.bookFee, Fmt.mad(q.fees.customerFee, lang)),
              InfoRow(l.commonTotal, Fmt.mad(q.fees.totalAmount, lang), bold: true),
            ],
            Text(l.bookingsValidUntil(Fmt.date(q.validUntil, lang)), style: const TextStyle(fontSize: 13)),
            if (q.bookingReference != null)
              TextButton(
                onPressed: () => context.push(
                  b.viewerRole == 'provider'
                      ? '/pro/bookings/${q.bookingReference}'
                      : '/bookings/${q.bookingReference}',
                ),
                child: Text(q.bookingReference!),
              )
            else if (b.viewerRole == 'customer' && q.status == 'pending') ...[
              const SizedBox(height: 8),
              FilledButton(onPressed: () => _acceptQuote(q), child: Text(l.bookingsAcceptQuote)),
              TextButton(
                onPressed: () => _act(() => context.api.declineQuote(q.id)),
                child: Text(l.bookingsDeclineQuote),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ReviewSheet extends StatefulWidget {
  const _ReviewSheet();

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  int _rating = 5;
  final _comment = TextEditingController();

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return _SheetFrame(
      title: l.bookingsReview,
      children: [
        Text(l.bookingsRating),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 1; i <= 5; i++)
              IconButton(
                tooltip: '$i',
                iconSize: 36,
                onPressed: () => setState(() => _rating = i),
                icon: Icon(i <= _rating ? Icons.star_rounded : Icons.star_outline_rounded, color: Brand.amber600),
              ),
          ],
        ),
        TextField(
          controller: _comment,
          minLines: 3,
          maxLines: 6,
          decoration: InputDecoration(labelText: l.bookingsComment),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, (_rating, _comment.text.trim())),
          child: Text(l.bookingsSendReview),
        ),
      ],
    );
  }
}

class _DisputeSheet extends StatefulWidget {
  const _DisputeSheet({required this.asProvider});

  final bool asProvider;

  @override
  State<_DisputeSheet> createState() => _DisputeSheetState();
}

class _DisputeSheetState extends State<_DisputeSheet> {
  late String _reason = widget.asProvider ? 'customer_issue' : 'no_show';
  final _description = TextEditingController();

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final reasons = widget.asProvider
        ? const ['customer_issue', 'other']
        : const ['no_show', 'poor_quality', 'incomplete', 'damage', 'overcharge', 'other'];
    return _SheetFrame(
      title: l.bookingsDispute,
      children: [
        DropdownButtonFormField<String>(
          initialValue: _reason,
          decoration: InputDecoration(labelText: l.bookingsDisputeReason),
          items: [for (final r in reasons) DropdownMenuItem(value: r, child: Text(disputeReasonLabel(l, r)))],
          onChanged: (v) => setState(() => _reason = v ?? _reason),
        ),
        TextField(
          controller: _description,
          minLines: 3,
          maxLines: 6,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(labelText: l.bookingsDisputeDescription),
        ),
        FilledButton(
          onPressed: _description.text.trim().length < 10
              ? null
              : () => Navigator.pop(context, (_reason, _description.text.trim())),
          child: Text(l.bookingsOpenDispute),
        ),
      ],
    );
  }
}

class _AcceptSheet extends StatefulWidget {
  const _AcceptSheet({required this.needsPrice});

  final bool needsPrice;

  @override
  State<_AcceptSheet> createState() => _AcceptSheetState();
}

class _AcceptSheetState extends State<_AcceptSheet> {
  final _price = TextEditingController();
  final _note = TextEditingController();

  @override
  void dispose() {
    _price.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final amount = Fmt.parseMad(_price.text);
    return _SheetFrame(
      title: l.proAccept,
      children: [
        if (widget.needsPrice)
          TextField(
            controller: _price,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(labelText: l.proAcceptPrice, suffixText: 'MAD'),
          ),
        TextField(
          controller: _note,
          minLines: 2,
          maxLines: 4,
          decoration: InputDecoration(labelText: l.proAcceptNote),
        ),
        FilledButton(
          onPressed: widget.needsPrice && (amount == null || amount <= 0)
              ? null
              : () => Navigator.pop(context, (widget.needsPrice ? amount : null, _note.text.trim())),
          child: Text(l.proAccept),
        ),
      ],
    );
  }
}

class _QuoteSheet extends StatefulWidget {
  const _QuoteSheet();

  @override
  State<_QuoteSheet> createState() => _QuoteSheetState();
}

class _QuoteSheetState extends State<_QuoteSheet> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _amount = TextEditingController();
  final _duration = TextEditingController(text: '120');
  final _valid = TextEditingController(text: '7');

  @override
  void dispose() {
    for (final c in [_title, _description, _amount, _duration, _valid]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final amount = Fmt.parseMad(_amount.text);
    final ready = _title.text.trim().isNotEmpty && amount != null && amount > 0;
    return _SheetFrame(
      title: l.proSendQuote,
      children: [
        TextField(
          controller: _title,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(labelText: l.proQuoteTitle),
        ),
        TextField(
          controller: _description,
          minLines: 2,
          maxLines: 5,
          decoration: InputDecoration(labelText: l.proServiceDescription),
        ),
        TextField(
          controller: _amount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(labelText: l.proQuoteAmount, suffixText: 'MAD'),
        ),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _duration,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l.proQuoteDuration),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _valid,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l.proQuoteValidity),
              ),
            ),
          ],
        ),
        FilledButton(
          onPressed: !ready
              ? null
              : () => Navigator.pop(context, <String, Object>{
                  'title': _title.text.trim(),
                  'description': _description.text.trim(),
                  'amount': amount,
                  'duration': int.tryParse(_duration.text) ?? 120,
                  'valid': int.tryParse(_valid.text) ?? 7,
                }),
          child: Text(l.proSendQuote),
        ),
      ],
    );
  }
}

/// Padding, title and keyboard inset shared by the bottom sheets above.
class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            for (final child in children) Padding(padding: const EdgeInsets.only(bottom: 12), child: child),
          ],
        ),
      ),
    );
  }
}
