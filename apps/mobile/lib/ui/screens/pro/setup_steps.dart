import 'package:material_ui/material_ui.dart';

import '../../../theme.dart';
import '../../l10n.dart';
import '../../widgets/common.dart';

/// What is left to set up before a profile is complete, one step after the other.
class SetupSteps extends StatelessWidget {
  const SetupSteps({super.key, required this.checklist, required this.onOpen});

  /// Item -> done, as the API counts them.
  final Map<String, bool> checklist;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final scheme = Theme.of(context).colorScheme;
    // Services and hours come first: customers cannot book without them.
    final steps = [
      ('services', l.proCheckServices, '/pro/services'),
      ('availability', l.proCheckAvailability, '/pro/availability'),
      ('bio', l.proCheckBio, '/pro/profile'),
      ('avatar', l.proCheckAvatar, '/pro/profile'),
      ('portfolio', l.proCheckPortfolio, '/pro/profile'),
      ('payout_account', l.proCheckPayoutAccount, '/pro/profile'),
    ];
    final done = [
      for (final (key, _, _) in steps)
        if (checklist[key] ?? false) key,
    ];
    final next = steps.where((step) => !done.contains(step.$1)).firstOrNull;
    if (next == null) return const SizedBox.shrink();
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text(
                l.proChecklist,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(l.proStepsDone(done.length, steps.length), style: TextStyle(color: scheme.onSurfaceVariant)),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: done.length / steps.length,
            minHeight: 8,
            borderRadius: const BorderRadius.all(Radius.circular(8)),
            semanticsLabel: l.proChecklist,
          ),
          const SizedBox(height: 8),
          for (final (key, label, path) in steps)
            _Step(label: label, done: done.contains(key), onTap: () => onOpen(path)),
          const SizedBox(height: 8),
          FilledButton(onPressed: () => onOpen(next.$3), child: Text(next.$2)),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.label, required this.done, required this.onTap});

  final String label;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Semantics(
      checked: done,
      child: InkWell(
        onTap: done ? null : onTap,
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              Icon(
                done ? Icons.check_circle : Icons.radio_button_unchecked,
                color: done ? context.tones.done.foreground : muted,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: done ? TextStyle(color: muted, decoration: TextDecoration.lineThrough) : null,
                ),
              ),
              if (!done) Icon(Icons.chevron_right, color: muted),
            ],
          ),
        ),
      ),
    );
  }
}
