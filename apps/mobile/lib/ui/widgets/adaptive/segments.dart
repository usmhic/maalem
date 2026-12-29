import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'platform.dart';

/// One choice out of two to four, all visible.
class Segments<T extends Object> extends StatelessWidget {
  const Segments({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.oneLine = false,
  });

  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;

  /// Single words, which get smaller rather than break in two on a small phone.
  final bool oneLine;

  void _change(T? next) {
    if (next == null || next == value) return;
    Haptics.select();
    onChanged(next);
  }

  Widget _fit(Widget label) => oneLine ? FittedBox(fit: BoxFit.scaleDown, child: label) : label;

  @override
  Widget build(BuildContext context) {
    if (isApple(context)) {
      return CupertinoSlidingSegmentedControl<T>(
        groupValue: value,
        onValueChanged: _change,
        children: {
          for (final MapEntry(:key, value: label) in options.entries)
            key: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
              child: _fit(
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Theme.of(context).colorScheme.onSurface),
                ),
              ),
            ),
        },
      );
    }
    return SegmentedButton<T>(
      showSelectedIcon: false,
      segments: [
        for (final MapEntry(:key, value: label) in options.entries)
          ButtonSegment(
            value: key,
            label: _fit(Text(label, textAlign: TextAlign.center)),
          ),
      ],
      selected: {value},
      onSelectionChanged: (s) => _change(s.first),
    );
  }
}

/// Tabs under a screen's title, for a [DefaultTabController]: segments on an iPhone, Material tabs on Android.
class ScreenTabs extends StatelessWidget implements PreferredSizeWidget {
  const ScreenTabs({super.key, required this.labels});

  final List<String> labels;

  @override
  Size get preferredSize => const Size.fromHeight(kTextTabBarHeight);

  @override
  Widget build(BuildContext context) {
    if (!isApple(context)) return TabBar(tabs: [for (final label in labels) Tab(text: label)]);
    final controller = DefaultTabController.of(context);
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: SizedBox(
        width: 520,
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) => Segments<int>(
            options: {for (final (i, label) in labels.indexed) i: label},
            value: controller.index,
            onChanged: controller.animateTo,
          ),
        ),
      ),
    );
  }
}
