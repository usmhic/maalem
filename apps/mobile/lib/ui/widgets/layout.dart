import 'package:material_ui/material_ui.dart';

import '../layout.dart';

/// Keeps content in the middle and clear of the camera: as wide as a page of text or, when [wide],
/// a page of cards.
class Readable extends StatelessWidget {
  const Readable({super.key, required this.child, this.wide = false});

  final Widget child;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: wide ? Layout.wide : Layout.page),
          child: child,
        ),
      ),
    );
  }
}

/// A page that scrolls: [main] and then [side] on phones, next to each other where both fit.
class TwoColumns extends StatelessWidget {
  const TwoColumns({super.key, required this.main, required this.side});

  final List<Widget> main;
  final List<Widget> side;

  @override
  Widget build(BuildContext context) {
    const padding = EdgeInsets.fromLTRB(16, 8, 16, 32);
    Widget column(List<Widget> children) => Expanded(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
    return LayoutBuilder(
      builder: (context, constraints) => ListView(
        padding: padding,
        physics: const AlwaysScrollableScrollPhysics(),
        children: Layout.columns(constraints.maxWidth - padding.horizontal) == 1
            ? [...main, ...side]
            : [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [column(main), const SizedBox(width: 24), column(side)],
                ),
              ],
      ),
    );
  }
}

/// One line of a list of cards: [columns] of them, equally wide and high.
class CardRow extends StatelessWidget {
  const CardRow({super.key, required this.columns, required this.children});

  final int columns;
  final List<Widget> children;

  /// How many lines [count] cards take.
  static int lines(int count, int columns) => (count / columns).ceil();

  @override
  Widget build(BuildContext context) {
    if (columns == 1) return children.single;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < columns; i++) ...[
            if (i > 0) const SizedBox(width: Layout.gap),
            // The last line keeps its cards as wide as the ones above.
            Expanded(child: i < children.length ? children[i] : const SizedBox.shrink()),
          ],
        ],
      ),
    );
  }
}

/// All of a few cards, in as many columns as fit.
class CardGrid extends StatelessWidget {
  const CardGrid({super.key, required this.builder, this.columnsIn = Layout.columns});

  /// The cards to show in this many columns.
  final List<Widget> Function(int columns) builder;

  /// How many columns fit in a width. Small cards take more than the usual.
  final int Function(double width) columnsIn;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = columnsIn(constraints.maxWidth);
        final cards = builder(columns);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < cards.length; i += columns) ...[
              if (i > 0) const SizedBox(height: Layout.gap),
              CardRow(columns: columns, children: cards.skip(i).take(columns).toList()),
            ],
          ],
        );
      },
    );
  }
}
