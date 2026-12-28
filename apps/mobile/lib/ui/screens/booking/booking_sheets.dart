import 'package:material_ui/material_ui.dart';

import '../../../format.dart';
import '../../../theme.dart';
import '../../l10n.dart';
import '../../widgets/common.dart';

/// Stars and a comment. Returns both.
class ReviewSheet extends StatefulWidget {
  const ReviewSheet({super.key});

  @override
  State<ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<ReviewSheet> {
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
    return SheetFrame(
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
                onPressed: () {
                  Haptics.select();
                  setState(() => _rating = i);
                },
                icon: Icon(i <= _rating ? Icons.star_rounded : Icons.star_outline_rounded, color: context.tones.star),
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

/// What went wrong, in one of a few reasons and in words.
class DisputeSheet extends StatefulWidget {
  const DisputeSheet({super.key, required this.asProvider});

  final bool asProvider;

  @override
  State<DisputeSheet> createState() => _DisputeSheetState();
}

class _DisputeSheetState extends State<DisputeSheet> {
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
    return SheetFrame(
      title: l.bookingsDispute,
      children: [
        ChoiceField<String>(
          label: l.bookingsDisputeReason,
          value: _reason,
          options: {for (final r in reasons) r: disputeReasonLabel(l, r)},
          onChanged: (v) => setState(() => _reason = v),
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

/// A price, when the customer asked for one, and a note.
class AcceptSheet extends StatefulWidget {
  const AcceptSheet({super.key, required this.needsPrice});

  final bool needsPrice;

  @override
  State<AcceptSheet> createState() => _AcceptSheetState();
}

class _AcceptSheetState extends State<AcceptSheet> {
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
    return SheetFrame(
      title: l.proAccept,
      children: [
        if (widget.needsPrice)
          TextField(
            controller: _price,
            textInputAction: TextInputAction.next,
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

/// A price for work that was described in words.
class QuoteSheet extends StatefulWidget {
  const QuoteSheet({super.key});

  @override
  State<QuoteSheet> createState() => _QuoteSheetState();
}

class _QuoteSheetState extends State<QuoteSheet> {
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
    return SheetFrame(
      title: l.proSendQuote,
      children: [
        TextField(
          controller: _title,
          textInputAction: TextInputAction.next,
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
          textInputAction: TextInputAction.next,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(labelText: l.proQuoteAmount, suffixText: 'MAD'),
        ),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _duration,
                textInputAction: TextInputAction.next,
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
