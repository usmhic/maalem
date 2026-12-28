import 'package:material_ui/material_ui.dart';

import '../../api/models.dart';
import '../../format.dart';
import '../../theme.dart';
import '../l10n.dart';
import 'common.dart';

/// One review: stars, author, date, comment and the professional's reply.
class ReviewTile extends StatelessWidget {
  const ReviewTile({super.key, required this.review, this.trailing});

  final Review review;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final r = review;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Panel(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Stars(rating: r.rating.toDouble()),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    r.customerName,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(Fmt.date(r.createdAt, context.lang), style: TextStyle(color: muted, fontSize: 12)),
              ],
            ),
            if (r.title.isNotEmpty) Text(r.title, style: TextStyle(color: muted, fontSize: 13)),
            if (r.comment.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(r.comment, textDirection: contentDirection(r.comment)),
              ),
            if (r.providerReply.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: context.tones.info.background,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.providerReplyFrom,
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: context.tones.info.foreground),
                    ),
                    Text(r.providerReply, style: TextStyle(color: context.tones.info.foreground)),
                  ],
                ),
              ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
