import 'package:material_ui/material_ui.dart';

/// A panel from the bottom of the screen, clear of the clock when it is tall. Returns null when dismissed.
Future<T?> openSheet<T>(BuildContext context, WidgetBuilder builder) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: builder,
);

/// What sheets with a few fields share: a title, room for the keyboard, and scrolling when it does not all fit.
class SheetFrame extends StatelessWidget {
  const SheetFrame({super.key, this.title, required this.children});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final edge = MediaQuery.paddingOf(context).bottom;
    final title = this.title;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + (keyboard > edge ? keyboard : edge)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (title != null) Text(title, style: Theme.of(context).textTheme.titleLarge),
          ...children,
        ],
      ),
    );
  }
}
