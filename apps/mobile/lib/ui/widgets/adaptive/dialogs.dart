import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import 'platform.dart';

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
