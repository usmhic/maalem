import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../api/models.dart';
import '../../../format.dart';
import '../../../theme.dart';
import '../../l10n.dart';
import '../../widgets/common.dart';

/// What was booked, how it stands, and until when it waits.
class BookingHeader extends StatelessWidget {
  const BookingHeader({super.key, required this.booking});

  final BookingDetail booking;

  @override
  Widget build(BuildContext context) {
    final b = booking;
    final l = context.l;
    final lang = context.lang;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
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
              tone: context.tones.waiting,
            ),
          ),
      ],
    );
  }
}

/// The other person, with ways to reach them.
class BookingContact extends StatelessWidget {
  const BookingContact({super.key, required this.booking});

  final BookingDetail booking;

  @override
  Widget build(BuildContext context) {
    final b = booking;
    final l = context.l;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final isProvider = b.viewerRole == 'provider';
    return Section(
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
    );
  }
}

/// When and where.
class BookingPlace extends StatelessWidget {
  const BookingPlace({super.key, required this.booking});

  final BookingDetail booking;

  @override
  Widget build(BuildContext context) {
    final b = booking;
    final l = context.l;
    final lang = context.lang;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final isProvider = b.viewerRole == 'provider';
    return Section(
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
    );
  }
}

/// The price, with the fees that this person pays.
class BookingTotal extends StatelessWidget {
  const BookingTotal({super.key, required this.booking});

  final BookingDetail booking;

  @override
  Widget build(BuildContext context) {
    final b = booking;
    final l = context.l;
    final lang = context.lang;
    final isProvider = b.viewerRole == 'provider';
    return Section(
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
    );
  }
}

/// Everything that happened, with times.
class BookingHistory extends StatelessWidget {
  const BookingHistory({super.key, required this.booking});

  final BookingDetail booking;

  @override
  Widget build(BuildContext context) {
    final b = booking;
    final l = context.l;
    final lang = context.lang;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Section(
      title: l.bookingsHistory,
      child: Column(
        children: [
          for (final e in b.events)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.circle, size: 10),
              title: Text(statusLabel(l, e.toStatus)),
              subtitle: Text(
                [Fmt.dateTime(e.createdAt, lang), if (e.note.isNotEmpty) e.note].join('\n'),
                style: TextStyle(color: muted),
              ),
            ),
        ],
      ),
    );
  }
}

/// A price that the professional offers, and what the customer can do with it.
class QuoteCard extends StatelessWidget {
  const QuoteCard({
    super.key,
    required this.quote,
    required this.forCustomer,
    required this.onAccept,
    required this.onDecline,
  });

  final Quote quote;
  final bool forCustomer;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final q = quote;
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
            if (forCustomer) ...[
              InfoRow(l.bookFee, Fmt.mad(q.fees.customerFee, lang)),
              InfoRow(l.commonTotal, Fmt.mad(q.fees.totalAmount, lang), bold: true),
            ],
            Text(l.bookingsValidUntil(Fmt.date(q.validUntil, lang)), style: const TextStyle(fontSize: 13)),
            if (q.bookingReference != null)
              TextButton(
                onPressed: () => context.push(
                  forCustomer ? '/bookings/${q.bookingReference}' : '/pro/bookings/${q.bookingReference}',
                ),
                child: Text(q.bookingReference!),
              )
            else if (forCustomer && q.status == 'pending') ...[
              const SizedBox(height: 8),
              FilledButton(onPressed: onAccept, child: Text(l.bookingsAcceptQuote)),
              TextButton(onPressed: onDecline, child: Text(l.bookingsDeclineQuote)),
            ],
          ],
        ),
      ),
    );
  }
}
