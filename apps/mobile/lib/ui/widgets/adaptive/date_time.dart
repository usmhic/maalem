import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import 'platform.dart';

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
