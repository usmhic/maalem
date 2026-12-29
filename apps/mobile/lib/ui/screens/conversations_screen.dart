import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../api/models.dart';
import '../../format.dart';
import '../../state/scope.dart';
import '../l10n.dart';
import '../widgets/common.dart';
import '../widgets/sign_in_prompt.dart';

/// The list of conversations, newest first: with professionals, or (with [asProvider]) with one's customers.
class ConversationsScreen extends StatelessWidget {
  const ConversationsScreen({super.key, this.asProvider = false});

  final bool asProvider;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.messagesTitle)),
      body: ListenableBuilder(
        listenable: context.session,
        builder: (context, _) => context.session.isSignedIn
            ? _ConversationList(asProvider: asProvider)
            : SignInPrompt(message: l.appSignInToMessage, next: '/messages', icon: Icons.chat_bubble_outline),
      ),
    );
  }
}

class _ConversationList extends StatefulWidget {
  const _ConversationList({required this.asProvider});

  final bool asProvider;

  @override
  State<_ConversationList> createState() => _ConversationListState();
}

class _ConversationListState extends State<_ConversationList> {
  late Future<List<Conversation>> _conversations;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _conversations = _load();
  }

  Future<List<Conversation>> _load() async => [
    for (final c in await context.api.conversations())
      if (c.asProvider == widget.asProvider) c,
  ];

  Future<void> _reload() async {
    final next = _load();
    setState(() {
      _conversations = next;
    });
    await next;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return AsyncBody(
      future: _conversations,
      onRetry: _reload,
      builder: (context, conversations) => RefreshIndicator.adaptive(
        onRefresh: _reload,
        child: Readable(
          child: conversations.isEmpty
              ? ListView(
                  children: [EmptyState(message: l.messagesEmpty, icon: Icons.forum_outlined)],
                )
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: conversations.length,
                  separatorBuilder: (_, _) => const Divider(height: 1, indent: 72),
                  itemBuilder: (context, i) => _ConversationTile(conversation: conversations[i], onReturn: _reload),
                ),
        ),
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({required this.conversation, required this.onReturn});

  final Conversation conversation;
  final VoidCallback onReturn;

  @override
  Widget build(BuildContext context) {
    final c = conversation;
    final unread = c.unreadCount > 0;
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Avatar(name: c.counterpartName, url: c.counterpartAvatarUrl),
      title: Text(c.counterpartName, style: TextStyle(fontWeight: unread ? FontWeight.w800 : FontWeight.w600)),
      subtitle: Text(
        c.lastMessage ?? '',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: unread ? theme.colorScheme.onSurface : null),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (c.lastMessageAt != null) Text(Fmt.date(c.lastMessageAt, context.lang), style: theme.textTheme.bodySmall),
          if (unread) ...[const SizedBox(height: 4), Badge(label: Text('${c.unreadCount}'))],
        ],
      ),
      onTap: () async {
        await context.push('/messages/${c.id}');
        onReturn();
      },
    );
  }
}
