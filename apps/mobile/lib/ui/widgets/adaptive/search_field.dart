import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'platform.dart';

/// A search box: iOS's rounded grey field, or Material 3's search bar.
class SearchField extends StatelessWidget {
  const SearchField({super.key, required this.controller, required this.hint, required this.onSubmit, this.onClear});

  final TextEditingController controller;
  final String hint;
  final VoidCallback onSubmit;

  /// Called after the text was cleared, for screens that show results as they are.
  final VoidCallback? onClear;

  void _clear() {
    controller.clear();
    onClear?.call();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background = Theme.of(context).inputDecorationTheme.fillColor;
    if (isApple(context)) {
      return CupertinoSearchTextField(
        controller: controller,
        placeholder: hint,
        backgroundColor: background,
        style: TextStyle(color: scheme.onSurface, fontSize: 17),
        placeholderStyle: TextStyle(color: scheme.onSurfaceVariant, fontSize: 17),
        itemColor: scheme.onSurfaceVariant,
        padding: const EdgeInsetsDirectional.fromSTEB(6, 12, 6, 12),
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        onSubmitted: (_) => onSubmit(),
        onSuffixTap: _clear,
      );
    }
    return SearchBar(
      // As wide as the cards below it.
      constraints: const BoxConstraints(minHeight: 56),
      controller: controller,
      hintText: hint,
      elevation: const WidgetStatePropertyAll(0),
      backgroundColor: WidgetStatePropertyAll(background),
      padding: const WidgetStatePropertyAll(EdgeInsetsDirectional.only(start: 16, end: 4)),
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => onSubmit(),
      leading: Icon(Icons.search, color: scheme.onSurfaceVariant),
      trailing: [
        ValueListenableBuilder(
          valueListenable: controller,
          builder: (context, text, _) => text.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  icon: const Icon(Icons.clear),
                  tooltip: MaterialLocalizations.of(context).clearButtonTooltip,
                  onPressed: _clear,
                ),
        ),
      ],
    );
  }
}
