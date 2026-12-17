import 'package:material_ui/material_ui.dart';

import '../../../api/models.dart';
import '../../../state/scope.dart';
import '../../l10n.dart';
import '../../widgets/common.dart';
import '../../widgets/paged_list.dart';
import '../../widgets/review_tile.dart';

/// Reviews customers left, with a public reply for each.
class ProReviewsScreen extends StatefulWidget {
  const ProReviewsScreen({super.key});

  @override
  State<ProReviewsScreen> createState() => _ProReviewsScreenState();
}

class _ProReviewsScreenState extends State<ProReviewsScreen> {
  final _list = GlobalKey<PagedListState<Review>>();

  Future<void> _reply(Review review) async {
    final l = context.l;
    final reply = await promptText(
      context,
      title: l.proReply,
      hint: l.proReplyPlaceholder,
      confirmLabel: l.commonSend,
      required: true,
    );
    if (reply == null || !mounted) return;
    if (await runAction(context, () => context.api.replyToReview(review.id, reply), success: l.commonSaved)) {
      await _list.currentState?.reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.proReviews)),
      body: PagedList<Review>(
        key: _list,
        load: (page) => context.api.receivedReviews(page: page),
        empty: EmptyState(message: l.proAreaNoReviews, icon: Icons.reviews_outlined),
        itemBuilder: (context, r) => ReviewTile(
          review: r,
          trailing: r.providerReply.isEmpty
              ? Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    onPressed: () => _reply(r),
                    icon: const Icon(Icons.reply),
                    label: Text(l.proReply),
                  ),
                )
              : null,
        ),
      ),
    );
  }
}
