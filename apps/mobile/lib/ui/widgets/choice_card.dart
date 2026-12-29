import 'package:material_ui/material_ui.dart';

/// A large answer to a question: an icon, a title and a line about it. With [selected], one of several
/// that stay on screen; without, it leads somewhere.
class ChoiceCard extends StatelessWidget {
  const ChoiceCard({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
    required this.onTap,
    this.selected,
  });

  final IconData icon;
  final String title;
  final String text;
  final VoidCallback onTap;
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final chosen = selected ?? false;
    return Semantics(
      button: selected == null,
      inMutuallyExclusiveGroup: selected != null,
      checked: selected,
      child: Card(
        clipBehavior: Clip.antiAlias,
        color: chosen ? scheme.primaryContainer : null,
        shape: chosen
            ? RoundedRectangleBorder(
                borderRadius: const BorderRadius.all(Radius.circular(14)),
                side: BorderSide(color: scheme.primary, width: 2),
              )
            : null,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: chosen ? scheme.primary : scheme.primaryContainer,
                  foregroundColor: chosen ? scheme.onPrimary : scheme.onPrimaryContainer,
                  child: Icon(icon),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      Text(text, style: TextStyle(color: scheme.onSurfaceVariant)),
                    ],
                  ),
                ),
                if (selected == null) Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
