import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../sheet.dart';
import 'platform.dart';
import 'search_field.dart';

/// Lists longer than this get a search box.
const _searchFrom = 10;

/// Choose one of [options] in a sheet. Returns null when dismissed; the choice itself comes wrapped,
/// because it can be null too ("all cities").
Future<(T,)?> choose<T>(BuildContext context, {required String title, required Map<T, String> options, T? value}) =>
    openSheet<(T,)>(context, (_) => _ChoiceSheet<T>(title: title, options: options, value: value));

class _ChoiceSheet<T> extends StatefulWidget {
  const _ChoiceSheet({required this.title, required this.options, this.value});

  final String title;
  final Map<T, String> options;
  final T? value;

  @override
  State<_ChoiceSheet<T>> createState() => _ChoiceSheetState<T>();
}

class _ChoiceSheetState<T> extends State<_ChoiceSheet<T>> {
  final _filter = TextEditingController();

  @override
  void dispose() {
    _filter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(widget.title, style: theme.textTheme.titleLarge),
          ),
          if (widget.options.length > _searchFrom)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: SearchField(
                controller: _filter,
                hint: MaterialLocalizations.of(context).searchFieldLabel,
                onSubmit: () => FocusScope.of(context).unfocus(),
              ),
            ),
          Flexible(
            child: ValueListenableBuilder(
              valueListenable: _filter,
              builder: (context, filter, _) {
                final wanted = filter.text.trim().toLowerCase();
                final shown = [
                  for (final option in widget.options.entries)
                    if (option.value.toLowerCase().contains(wanted)) option,
                ];
                return ListView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.only(bottom: 16 + MediaQuery.paddingOf(context).bottom),
                  itemCount: shown.length,
                  itemBuilder: (context, i) {
                    final MapEntry(:key, value: label) = shown[i];
                    final selected = key == widget.value;
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                      title: Text(label),
                      selected: selected,
                      trailing: selected ? Icon(isApple(context) ? CupertinoIcons.check_mark : Icons.check) : null,
                      onTap: () {
                        Haptics.select();
                        Navigator.pop(context, (key,));
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// A form field whose value is picked from a list in a sheet.
class ChoiceField<T> extends FormField<T> {
  ChoiceField({
    super.key,
    required String label,
    required Map<T, String> options,
    required T? value,
    required ValueChanged<T>? onChanged,
    super.validator,
    String? errorText,
  }) : super(
         initialValue: value,
         enabled: onChanged != null,
         builder: (field) {
           final context = field.context;
           final theme = Theme.of(context);
           final shown = options[field.value];
           Future<void> open() async {
             FocusScope.of(context).unfocus();
             final choice = await choose<T>(context, title: label, options: options, value: field.value);
             if (choice == null || !field.mounted) return;
             field.didChange(choice.$1);
             onChanged?.call(choice.$1);
           }

           return Semantics(
             button: true,
             enabled: onChanged != null,
             child: InkWell(
               onTap: onChanged == null ? null : open,
               borderRadius: const BorderRadius.all(Radius.circular(10)),
               child: InputDecorator(
                 isEmpty: shown == null,
                 decoration: InputDecoration(
                   labelText: label,
                   errorText: field.errorText ?? errorText,
                   enabled: onChanged != null,
                   suffixIcon: Icon(
                     isApple(context) ? CupertinoIcons.chevron_up_chevron_down : Icons.unfold_more,
                     size: 20,
                   ),
                 ),
                 child: Text(
                   shown ?? '',
                   maxLines: 1,
                   overflow: TextOverflow.ellipsis,
                   style: theme.textTheme.bodyLarge?.copyWith(color: onChanged == null ? theme.disabledColor : null),
                 ),
               ),
             ),
           );
         },
       );

  @override
  FormFieldState<T> createState() => _ChoiceFieldState<T>();
}

class _ChoiceFieldState<T> extends FormFieldState<T> {
  @override
  void didUpdateWidget(ChoiceField<T> old) {
    super.didUpdateWidget(old);
    // The screen can change the value too, for example a district when its city changes.
    if (widget.initialValue != old.initialValue && widget.initialValue != value) setValue(widget.initialValue);
  }
}
