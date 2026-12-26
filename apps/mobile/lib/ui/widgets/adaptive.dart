import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';

/// Pieces that take the shape people know from the rest of their phone: Cupertino on an iPhone,
/// Material 3 on Android. Screens use these instead of choosing a platform themselves.
bool isApple(BuildContext context) => switch (Theme.of(context).platform) {
  TargetPlatform.iOS || TargetPlatform.macOS => true,
  _ => false,
};

/// Small taps under the finger. Phones without them, or with them turned off, ignore the call.
abstract final class Haptics {
  /// A choice changed: a tab, a chip, a star.
  static void select() => unawaited(HapticFeedback.selectionClick());

  /// Something was saved or sent.
  static void success() => unawaited(HapticFeedback.successNotification());

  /// Something didn't work.
  static void error() => unawaited(HapticFeedback.errorNotification());
}

/// One choice out of two to four, all visible.
class Segments<T extends Object> extends StatelessWidget {
  const Segments({super.key, required this.options, required this.value, required this.onChanged});

  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;

  void _change(T? next) {
    if (next == null || next == value) return;
    Haptics.select();
    onChanged(next);
  }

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
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Theme.of(context).colorScheme.onSurface),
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
            label: Text(label, textAlign: TextAlign.center),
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: SizedBox(
        width: double.infinity,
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

/// Lists longer than this get a search box.
const _searchFrom = 10;

/// Choose one of [options] in a sheet. Returns null when dismissed; the choice itself comes wrapped,
/// because it can be null too ("all cities").
Future<(T,)?> choose<T>(BuildContext context, {required String title, required Map<T, String> options, T? value}) =>
    showModalBottomSheet<(T,)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => _ChoiceSheet<T>(title: title, options: options, value: value),
    );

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

/// iOS's wheel, in a panel at the bottom of the screen.
Future<DateTime?> _wheel(
  BuildContext context, {
  required CupertinoDatePickerMode mode,
  required DateTime initial,
  DateTime? first,
  DateTime? last,
}) {
  var picked = initial;
  final l = context.l;
  return showCupertinoModalPopup<DateTime>(
    context: context,
    builder: (context) => Container(
      color: CupertinoColors.systemBackground.resolveFrom(context),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CupertinoButton(onPressed: () => Navigator.pop(context), child: Text(l.commonCancel)),
                CupertinoButton(
                  onPressed: () => Navigator.pop(context, picked),
                  child: Text(l.commonConfirm, style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            SizedBox(
              height: 216,
              child: CupertinoDatePicker(
                mode: mode,
                initialDateTime: initial,
                minimumDate: first,
                maximumDate: last,
                minuteInterval: 5,
                use24hFormat: true,
                onDateTimeChanged: (value) => picked = value,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _in24Hours(BuildContext context, Widget? child) =>
    MediaQuery(data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: child!);

/// A time of day. Morocco reads the clock over 24 hours.
Future<TimeOfDay?> pickTime(BuildContext context, TimeOfDay initial) async {
  if (!isApple(context)) return showTimePicker(context: context, initialTime: initial, builder: _in24Hours);
  // The wheel moves in steps of five minutes and refuses to start between two of them.
  final start = DateTime(2000, 1, 1, initial.hour, initial.minute - initial.minute % 5);
  final picked = await _wheel(context, mode: CupertinoDatePickerMode.time, initial: start);
  return picked == null ? null : TimeOfDay.fromDateTime(picked);
}

/// A day and a time within the next [days] days: one wheel on iOS, a calendar then a clock on Android.
Future<DateTime?> pickDateTime(BuildContext context, {required int days}) async {
  final now = DateTime.now();
  final last = now.add(Duration(days: days));
  final tomorrow = DateTime(now.year, now.month, now.day + 1, 9);
  if (isApple(context)) {
    return _wheel(context, mode: CupertinoDatePickerMode.dateAndTime, initial: tomorrow, first: now, last: last);
  }
  final date = await showDatePicker(context: context, firstDate: now, lastDate: last, initialDate: tomorrow);
  if (date == null || !context.mounted) return null;
  final time = await pickTime(context, TimeOfDay.fromDateTime(tomorrow));
  return time == null ? null : DateTime(date.year, date.month, date.day, time.hour, time.minute);
}

/// Ask before something that matters.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  String? message,
  String? confirmLabel,
  bool danger = false,
}) async {
  final l = context.l;
  final label = Text(confirmLabel ?? l.commonConfirm);
  if (isApple(context)) {
    final result = await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(title),
        content: message == null ? null : Text(message),
        actions: [
          CupertinoDialogAction(onPressed: () => Navigator.pop(context, false), child: Text(l.commonCancel)),
          CupertinoDialogAction(
            isDefaultAction: !danger,
            isDestructiveAction: danger,
            onPressed: () => Navigator.pop(context, true),
            child: label,
          ),
        ],
      ),
    );
    return result ?? false;
  }
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: message == null ? null : Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.commonCancel)),
        FilledButton(
          style: danger ? FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error) : null,
          onPressed: () => Navigator.pop(context, true),
          child: label,
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Ask for one line or paragraph of text. Returns null when cancelled.
Future<String?> promptText(
  BuildContext context, {
  required String title,
  String? label,
  String? hint,
  String? message,
  String? confirmLabel,
  bool required = false,
  bool multiline = true,
  TextInputType? keyboardType,
}) {
  Widget dialog(BuildContext context) => _PromptDialog(
    title: title,
    label: label,
    hint: hint,
    message: message,
    confirmLabel: confirmLabel,
    required: required,
    multiline: multiline,
    keyboardType: keyboardType,
  );
  return isApple(context)
      ? showCupertinoDialog<String>(context: context, builder: dialog)
      : showDialog<String>(context: context, builder: dialog);
}

class _PromptDialog extends StatefulWidget {
  const _PromptDialog({
    required this.title,
    this.label,
    this.hint,
    this.message,
    this.confirmLabel,
    required this.required,
    required this.multiline,
    this.keyboardType,
  });

  final String title;
  final String? label;
  final String? hint;
  final String? message;
  final String? confirmLabel;
  final bool required;
  final bool multiline;
  final TextInputType? keyboardType;

  @override
  State<_PromptDialog> createState() => _PromptDialogState();
}

class _PromptDialogState extends State<_PromptDialog> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final value = _text.text.trim();
    final submit = widget.required && value.isEmpty ? null : () => Navigator.pop(context, value);
    final keyboard = widget.keyboardType ?? (widget.multiline ? TextInputType.multiline : TextInputType.text);
    final confirmLabel = Text(widget.confirmLabel ?? l.commonConfirm);
    final message = widget.message;

    if (isApple(context)) {
      return CupertinoAlertDialog(
        title: Text(widget.title),
        content: Column(
          children: [
            if (message != null) Text(message),
            const SizedBox(height: 12),
            CupertinoTextField(
              controller: _text,
              autofocus: true,
              keyboardType: keyboard,
              minLines: widget.multiline ? 2 : 1,
              maxLines: widget.multiline ? 5 : 1,
              placeholder: widget.hint ?? widget.label,
              padding: const EdgeInsets.all(10),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
        actions: [
          CupertinoDialogAction(onPressed: () => Navigator.pop(context), child: Text(l.commonCancel)),
          CupertinoDialogAction(isDefaultAction: true, onPressed: submit, child: confirmLabel),
        ],
      );
    }
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (message != null) ...[Text(message), const SizedBox(height: 12)],
          TextField(
            controller: _text,
            autofocus: true,
            keyboardType: keyboard,
            minLines: widget.multiline ? 2 : 1,
            maxLines: widget.multiline ? 5 : 1,
            decoration: InputDecoration(labelText: widget.label, hintText: widget.hint),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.commonCancel)),
        FilledButton(onPressed: submit, child: confirmLabel),
      ],
    );
  }
}
