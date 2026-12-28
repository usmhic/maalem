import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../api/models.dart';
import '../../format.dart';
import '../../state/scope.dart';
import '../l10n.dart';
import '../widgets/common.dart';

/// One conversation with a professional or a customer.
///
/// New messages are fetched every few seconds while the screen is open.
class ConversationScreen extends StatefulWidget {
  const ConversationScreen({super.key, required this.id});

  final int id;

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  static const _pollEvery = Duration(seconds: 10);

  final _input = TextEditingController();
  final _scroll = ScrollController();
  Conversation? _conversation;
  List<Message> _messages = [];
  Object? _error;
  bool _loading = true;
  bool _sending = false;
  bool _hasOlder = true;
  bool _loadingOlder = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    _scroll.addListener(() {
      // The list is reversed: the top of the history is the end of the scroll.
      if (_scroll.position.extentAfter < 200) _loadOlder();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final api = context.api;
      final results = await Future.wait([api.conversation(widget.id), api.messages(widget.id)]);
      if (!mounted) return;
      setState(() {
        _conversation = results[0] as Conversation;
        _messages = results[1] as List<Message>;
        _hasOlder = _messages.length >= 50;
      });
      unawaited(api.markConversationRead(widget.id).catchError((_) {}));
      _timer ??= Timer.periodic(_pollEvery, (_) => _poll());
    } on Exception catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _poll() async {
    if (!mounted) return;
    try {
      final latest = await context.api.messages(widget.id);
      if (!mounted) return;
      final known = {for (final m in _messages) m.id};
      final fresh = latest.where((m) => !known.contains(m.id)).toList();
      if (fresh.isEmpty) return;
      setState(() => _messages = [..._messages, ...fresh]);
      unawaited(context.api.markConversationRead(widget.id).catchError((_) {}));
    } on Exception {
      // Try again at the next tick.
    }
  }

  Future<void> _loadOlder() async {
    if (_loadingOlder || !_hasOlder || _messages.isEmpty) return;
    _loadingOlder = true;
    try {
      final older = await context.api.messages(widget.id, before: _messages.first.id);
      if (!mounted) return;
      setState(() {
        _messages = [...older, ..._messages];
        _hasOlder = older.length >= 50;
      });
    } on Exception {
      // Scrolling up again retries.
    } finally {
      _loadingOlder = false;
    }
  }

  Future<void> _send() async {
    final body = _input.text.trim();
    if (body.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      final message = await context.api.sendMessage(widget.id, body);
      if (!mounted) return;
      _input.clear();
      setState(() => _messages = [..._messages.where((m) => m.id != message.id), message]);
    } on Exception catch (e) {
      if (mounted) showMessage(context, errorMessage(context.l, e), error: true);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final conversation = _conversation;
    return Scaffold(
      appBar: AppBar(
        title: conversation == null
            ? null
            : Row(
                children: [
                  Avatar(name: conversation.counterpartName, url: conversation.counterpartAvatarUrl, radius: 16),
                  const SizedBox(width: 10),
                  Expanded(child: Text(conversation.counterpartName, overflow: TextOverflow.ellipsis)),
                ],
              ),
      ),
      body: Builder(
        builder: (context) {
          if (_loading && conversation == null) return const Center(child: CircularProgressIndicator.adaptive());
          if (_error != null && conversation == null) return ErrorState(error: _error!, onRetry: _load);
          return Readable(
            child: Column(
              children: [
                Expanded(
                  child: _messages.isEmpty
                      ? EmptyState(message: l.messagesEmpty, icon: Icons.chat_bubble_outline)
                      : ListView.builder(
                          controller: _scroll,
                          reverse: true,
                          padding: const EdgeInsets.all(12),
                          itemCount: _messages.length,
                          itemBuilder: (context, i) {
                            final index = _messages.length - 1 - i;
                            final message = _messages[index];
                            final previous = index > 0 ? _messages[index - 1] : null;
                            final newDay =
                                previous == null ||
                                Fmt.date(previous.createdAt, context.lang) != Fmt.date(message.createdAt, context.lang);
                            return Column(
                              children: [
                                if (newDay) _DayDivider(date: message.createdAt),
                                _Bubble(message: message),
                              ],
                            );
                          },
                        ),
                ),
                _Composer(controller: _input, sending: _sending, onSend: _send),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DayDivider extends StatelessWidget {
  const _DayDivider({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Text(Fmt.date(date, context.lang), style: Theme.of(context).textTheme.labelSmall),
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});

  final Message message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final mine = message.mine;
    return Align(
      alignment: mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: FractionallySizedBox(
        widthFactor: 0.78,
        alignment: mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
        child: Align(
          alignment: mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 3),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: mine ? scheme.primary : scheme.surfaceContainerHighest,
              borderRadius: BorderRadiusDirectional.only(
                topStart: const Radius.circular(16),
                topEnd: const Radius.circular(16),
                bottomStart: Radius.circular(mine ? 16 : 4),
                bottomEnd: Radius.circular(mine ? 4 : 16),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  message.body,
                  textDirection: contentDirection(message.body),
                  style: TextStyle(color: mine ? scheme.onPrimary : scheme.onSurface),
                ),
                const SizedBox(height: 2),
                Text(
                  Fmt.time(message.createdAt, context.lang),
                  style: TextStyle(
                    fontSize: 11,
                    color: (mine ? scheme.onPrimary : scheme.onSurfaceVariant).withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({required this.controller, required this.sending, required this.onSend});

  final TextEditingController controller;
  final bool sending;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 8, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(hintText: l.messagesPlaceholder),
              ),
            ),
            const SizedBox(width: 4),
            IconButton.filled(
              tooltip: l.commonSend,
              onPressed: sending ? null : onSend,
              icon: sending
                  ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator.adaptive(strokeWidth: 2))
                  : const Icon(Icons.send_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
