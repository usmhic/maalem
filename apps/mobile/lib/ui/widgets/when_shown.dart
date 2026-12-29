import 'package:flutter/widgets.dart';

/// Tells a tab that people came back to it, so it can bring its figures up to date. Tabs stay alive
/// behind the one on screen, with their animations stopped: that is what this listens to.
class WhenShown extends StatefulWidget {
  const WhenShown({super.key, required this.onShown, required this.child});

  /// Not called the first time: a tab loads by itself when it opens.
  final VoidCallback onShown;
  final Widget child;

  @override
  State<WhenShown> createState() => _WhenShownState();
}

class _WhenShownState extends State<WhenShown> {
  bool? _shown;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final shown = TickerMode.valuesOf(context).enabled;
    if (shown && _shown == false) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onShown();
      });
    }
    _shown = shown;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
