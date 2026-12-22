import 'package:material_ui/material_ui.dart';

import '../../../api/models.dart';
import '../../../format.dart';
import '../../../state/scope.dart';
import '../../l10n.dart';
import '../../widgets/common.dart';

/// Weekly opening hours and blocked periods (holidays, other commitments).
class AvailabilityScreen extends StatefulWidget {
  const AvailabilityScreen({super.key});

  @override
  State<AvailabilityScreen> createState() => _AvailabilityScreenState();
}

class _AvailabilityScreenState extends State<AvailabilityScreen> {
  late Future<void> _loading;

  /// Periods per weekday (0 = Monday), as editable "HH:MM" pairs.
  final _week = List.generate(7, (_) => <(String, String)>[]);
  List<TimeOff> _timeOff = [];
  bool _dirty = false;
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loading = _load();
  }

  Future<void> _load() async {
    final api = context.api;
    final results = await Future.wait([api.myAvailability(), api.timeOff()]);
    final rules = results[0] as List<AvailabilityRule>;
    for (final day in _week) {
      day.clear();
    }
    for (final r in rules..sort((a, b) => a.startTime.compareTo(b.startTime))) {
      _week[r.weekday].add((r.startTime, r.endTime));
    }
    _timeOff = results[1] as List<TimeOff>;
    _dirty = false;
  }

  Future<void> _reload() async {
    final next = _load();
    setState(() => _loading = next);
    await next;
    if (mounted) setState(() {});
  }

  Future<void> _save() async {
    final l = context.l;
    setState(() => _saving = true);
    final rules = [
      for (var day = 0; day < 7; day++)
        for (final (start, end) in _week[day]) AvailabilityRule(weekday: day, startTime: start, endTime: end),
    ];
    final ok = await runAction(context, () => context.api.saveAvailability(rules), success: l.commonSaved);
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (ok) _dirty = false;
    });
  }

  Future<String?> _pickTime(String initial) async {
    final parts = initial.split(':');
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1])),
      builder: (context, child) =>
          MediaQuery(data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: child!),
    );
    if (picked == null) return null;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(picked.hour)}:${two(picked.minute)}';
  }

  Future<void> _editPeriod(int day, int index, {required bool start}) async {
    final (from, to) = _week[day][index];
    final value = await _pickTime(start ? from : to);
    if (value == null) return;
    setState(() {
      _week[day][index] = start ? (value, to) : (from, value);
      _dirty = true;
    });
  }

  void _addPeriod(int day) => setState(() {
    final last = _week[day].isEmpty ? null : _week[day].last.$2;
    _week[day].add(last == null || last.compareTo('17:00') >= 0 ? ('09:00', '18:00') : (last, '18:00'));
    _dirty = true;
  });

  void _removePeriod(int day, int index) => setState(() {
    _week[day].removeAt(index);
    _dirty = true;
  });

  Future<void> _addTimeOff() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (range == null || !mounted) return;
    final reason = await promptText(
      context,
      title: context.l.proAddTimeOff,
      label: context.l.proReason,
      multiline: false,
    );
    if (reason == null || !mounted) return;
    // Whole days in Moroccan time: from the first day's midnight to the day after the last.
    final start = Fmt.isoInMorocco(DateTime(range.start.year, range.start.month, range.start.day));
    final end = Fmt.isoInMorocco(DateTime(range.end.year, range.end.month, range.end.day + 1));
    if (await runAction(context, () => context.api.addTimeOff(start, end, reason))) await _reload();
  }

  Future<void> _deleteTimeOff(TimeOff t) async {
    if (await runAction(context, () => context.api.deleteTimeOff(t.id))) await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final leave = await confirm(context, title: l.appUnsavedChanges, confirmLabel: l.appDiscard, danger: true);
        if (leave && context.mounted) {
          setState(() => _dirty = false);
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l.proAvailability)),
        bottomNavigationBar: _dirty
            ? SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: FilledButton(onPressed: _saving ? null : _save, child: Text(l.proAreaSave)),
                ),
              )
            : null,
        body: AsyncBody<void>(
          future: _loading,
          onRetry: _reload,
          builder: (context, _) => Readable(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Text(l.proHoursHint, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                Section(
                  title: l.proWeeklyHours,
                  child: Column(children: [for (var day = 0; day < 7; day++) _day(day)]),
                ),
                Section(
                  title: l.proTimeOff,
                  trailing: TextButton.icon(
                    onPressed: _addTimeOff,
                    icon: const Icon(Icons.add),
                    label: Text(l.proAddTimeOff),
                  ),
                  child: _timeOff.isEmpty
                      ? Text(l.proAreaNoTimeOff)
                      : Column(
                          children: [
                            for (final t in _timeOff)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(Icons.beach_access_outlined),
                                title: Text(
                                  '${Fmt.dateTime(t.startsAt, context.lang)} → ${Fmt.dateTime(t.endsAt, context.lang)}',
                                ),
                                subtitle: t.reason.isEmpty ? null : Text(t.reason),
                                trailing: IconButton(
                                  tooltip: l.proAreaRemove,
                                  onPressed: () => _deleteTimeOff(t),
                                  icon: const Icon(Icons.delete_outline),
                                ),
                              ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _day(int day) {
    final l = context.l;
    final periods = _week[day];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Panel(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 92,
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(weekdayLabel(l, day), style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (periods.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        l.proAreaClosedDay,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                      ),
                    ),
                  for (var i = 0; i < periods.length; i++)
                    Row(
                      children: [
                        TextButton(onPressed: () => _editPeriod(day, i, start: true), child: Text(periods[i].$1)),
                        const Text('–'),
                        TextButton(onPressed: () => _editPeriod(day, i, start: false), child: Text(periods[i].$2)),
                        IconButton(
                          tooltip: l.proAreaRemove,
                          onPressed: () => _removePeriod(day, i),
                          icon: const Icon(Icons.close, size: 18),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            IconButton(
              tooltip: l.proAddPeriod,
              onPressed: () => _addPeriod(day),
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
      ),
    );
  }
}
