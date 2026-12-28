import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../api/models.dart';
import '../../format.dart';
import '../../theme.dart';
import '../l10n.dart';
import 'common.dart';

/// One booking in a list: title, other party, date, status and total.
class BookingTile extends StatelessWidget {
  const BookingTile({super.key, required this.booking, this.asProvider = false});

  final BookingSummary booking;
  final bool asProvider;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final lang = context.lang;
    final b = booking;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(asProvider ? '/pro/bookings/${b.reference}' : '/bookings/${b.reference}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // The status sits beside the title, or below it when the two do not fit.
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 10,
                      children: [
                        Icon(categoryIcon(b.category.icon), size: 24, color: Theme.of(context).colorScheme.primary),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(b.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                              Text(l.bookingsWith(b.counterpart.name), style: TextStyle(color: muted)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    StatusBadge(b.status),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  _Meta(Icons.schedule, Fmt.dateTime(b.scheduledStart, lang)),
                  _Meta(Icons.place_outlined, b.district.name),
                  if (b.totalAmount != null) _Meta(Icons.payments_outlined, Fmt.mad(b.totalAmount, lang)),
                  _Meta(Icons.tag, b.reference),
                ],
              ),
              if (b.expiresAt != null && (b.status == 'pending' || b.status == 'awaiting_payment'))
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    l.bookingsExpiresAt(Fmt.dateTime(b.expiresAt, lang)),
                    style: TextStyle(color: context.tones.waiting.foreground, fontSize: 13),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: muted),
        const SizedBox(width: 4),
        Flexible(
          child: Text(text, style: TextStyle(fontSize: 13, color: muted)),
        ),
      ],
    );
  }
}
