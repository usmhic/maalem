import 'dart:ui';

/// How screens use a window: one column on phones; on tablets, foldables and phones on their side,
/// cards and columns side by side, and the tabs at the side instead of below.
abstract final class Layout {
  /// The widest a page of text and forms gets; longer lines are tiring to read.
  static const page = 720.0;

  /// The widest a page of cards gets, on the largest tablets.
  static const wide = 1120.0;

  /// The space between cards and columns.
  static const gap = 10.0;

  /// The narrowest a card may be before a list drops a column.
  static const _card = 320.0;

  /// How many cards fit side by side in [width].
  static int columns(double width) => ((width + gap) / (_card + gap)).floor().clamp(1, 3);

  /// A phone on its side: hardly any height, so only what matters.
  static bool short(Size window) => window.height < 480;

  /// Tabs at the side: where there is room for them, and where there is little height.
  static bool sideTabs(Size window) => window.width >= 840 || window.width >= 600 && short(window);
}
