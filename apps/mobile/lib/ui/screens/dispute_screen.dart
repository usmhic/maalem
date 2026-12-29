import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../api/models.dart';
import '../../format.dart';
import '../../state/scope.dart';
import '../../theme.dart';
import '../l10n.dart';
import '../widgets/common.dart';

/// A dispute about a booking: its status, the decision and the exchange with the team.
class DisputeScreen extends StatefulWidget {
  const DisputeScreen({super.key, required this.id});

  final int id;

  @override
  State<DisputeScreen> createState() => _DisputeScreenState();
}

class _DisputeScreenState extends State<DisputeScreen> {
  late Future<Dispute> _dispute;
  final _message = TextEditingController();
  bool _sending = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _dispute = context.api.dispute(widget.id);
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    final next = context.api.dispute(widget.id);
    setState(() {
      _dispute = next;
    });
    await next;
  }

  Future<void> _send() async {
    final body = _message.text.trim();
    if (body.isEmpty) return;
    setState(() => _sending = true);
    final ok = await runAction(context, () => context.api.postDisputeMessage(widget.id, body));
    if (!mounted) return;
    setState(() => _sending = false);
    if (ok) {
      _message.clear();
      await _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(
        title: FutureBuilder(
          future: _dispute,
          builder: (context, snapshot) =>
              Text(snapshot.hasData ? l.disputesTitle(snapshot.data!.bookingReference) : ''),
        ),
      ),
      body: AsyncBody(
        future: _dispute,
        onRetry: _reload,
        builder: (context, d) => RefreshIndicator.adaptive(
          onRefresh: _reload,
          child: Readable(child: _content(d)),
        ),
      ),
    );
  }

  Widget _content(Dispute d) {
    final l = context.l;
    final lang = context.lang;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final resolved = d.status == 'resolved';
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                d.bookingTitle,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            Pill(label: disputeStatusLabel(l, d.status), tone: resolved ? context.tones.done : context.tones.waiting),
          ],
        ),
        TextButton.icon(
          style: TextButton.styleFrom(padding: EdgeInsets.zero, alignment: AlignmentDirectional.centerStart),
          onPressed: () => context.push('/bookings/${d.bookingReference}'),
          icon: const Icon(Icons.receipt_long_outlined, size: 18),
          label: Text(d.bookingReference),
        ),
        Panel(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(disputeReasonLabel(l, d.reason), style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(d.description),
              const SizedBox(height: 4),
              Text(Fmt.dateTime(d.createdAt, lang), style: TextStyle(color: muted, fontSize: 12)),
            ],
          ),
        ),
        if (resolved)
          Section(
            title: l.disputesResolution,
            child: Panel(
              color: context.tones.done.background,
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    resolutionLabel(l, d.resolution),
                    style: TextStyle(fontWeight: FontWeight.w700, color: context.tones.done.foreground),
                  ),
                  if (d.refundAmount > 0)
                    Text(Fmt.mad(d.refundAmount, lang), style: TextStyle(color: context.tones.done.foreground)),
                  if (d.resolutionNote.isNotEmpty)
                    Text(d.resolutionNote, style: TextStyle(color: context.tones.done.foreground)),
                ],
              ),
            ),
          ),
        Section(
          title: l.messagesTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final m in d.messages)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Panel(
                    padding: const EdgeInsets.all(12),
                    color: m.fromStaff ? context.tones.info.background : null,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                m.mine ? l.messagesYou : (m.fromStaff ? l.disputesTeam : m.authorName),
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: m.fromStaff ? context.tones.info.foreground : null,
                                ),
                              ),
                            ),
                            Text(Fmt.dateTime(m.createdAt, lang), style: TextStyle(color: muted, fontSize: 12)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(m.body, style: m.fromStaff ? TextStyle(color: context.tones.info.foreground) : null),
                      ],
                    ),
                  ),
                ),
              if (!resolved) ...[
                TextField(
                  controller: _message,
                  minLines: 2,
                  maxLines: 6,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(labelText: l.disputesAddMessage),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FilledButton(
                    onPressed: _sending || _message.text.trim().isEmpty ? null : _send,
                    child: Text(l.commonSend),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
