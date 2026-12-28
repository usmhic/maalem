import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../api/models.dart';
import '../../format.dart';
import '../../theme.dart';
import '../l10n.dart';
import 'common.dart';

/// A professional in search results and recommendations.
class ProviderTile extends StatelessWidget {
  const ProviderTile({super.key, required this.provider});

  final ProviderCard provider;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final p = provider;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/pros/${p.slug}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Avatar(name: p.displayName, url: p.avatarUrl, radius: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            p.displayName,
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (p.isVerified) ...[
                          const SizedBox(width: 6),
                          Tooltip(
                            message: l.commonVerified,
                            child: Icon(Icons.verified_rounded, size: 18, color: context.tones.verified),
                          ),
                        ],
                      ],
                    ),
                    if (p.headline.isNotEmpty)
                      Text(
                        p.headline,
                        textDirection: contentDirection(p.headline),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: muted),
                      ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (p.ratingCount > 0)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.star_rounded, size: 16, color: context.tones.star),
                              const SizedBox(width: 2),
                              Flexible(
                                child: Text(
                                  '${p.ratingAvg.toStringAsFixed(1)} · ${l.commonReviews(p.ratingCount)}',
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        Text(l.commonJobs(p.completedJobs), style: TextStyle(fontSize: 13, color: muted)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        for (final c in p.categories.take(3))
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(categoryIcon(c.icon), size: 15, color: muted),
                              const SizedBox(width: 3),
                              Flexible(child: Text(c.name, style: const TextStyle(fontSize: 13))),
                            ],
                          ),
                      ],
                    ),
                    if (p.startingPrice != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        '${l.commonFrom} ${Fmt.mad(p.startingPrice, context.lang)}',
                        style: TextStyle(fontWeight: FontWeight.w600, color: theme.colorScheme.primary),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
