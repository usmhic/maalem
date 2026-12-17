import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../api/models.dart';
import '../../format.dart';
import '../../state/scope.dart';
import '../l10n.dart';
import '../widgets/common.dart';
import '../widgets/paged_list.dart';

/// In-app notifications. Tapping one opens what it is about.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _list = GlobalKey<PagedListState<AppNotification>>();

  Future<void> _markAll() async {
    if (await runAction(context, context.api.markAllNotificationsRead)) {
      await _list.currentState?.reload();
    }
  }

  Future<void> _open(AppNotification n) async {
    final api = context.api;
    if (n.unread) {
      try {
        await api.markNotificationRead(n.id);
      } on Exception {
        // Opening still works; the read mark is best effort.
      }
    }
    if (!mounted) return;
    final path = _pathOf(n);
    if (path != null) await context.push(path);
    await _list.currentState?.reload();
  }

  /// Notifications carry the web path of what they are about; the app uses the same paths.
  String? _pathOf(AppNotification n) {
    final path = n.data['path'];
    if (path is String && path.startsWith('/') && !path.startsWith('//')) return path;
    final reference = n.bookingReference;
    return reference == null ? null : '/bookings/$reference';
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.notificationsTitle),
        actions: [IconButton(tooltip: l.notificationsMarkAll, onPressed: _markAll, icon: const Icon(Icons.done_all))],
      ),
      body: PagedList<AppNotification>(
        key: _list,
        load: (page) => context.api.notifications(page: page),
        padding: const EdgeInsets.symmetric(vertical: 8),
        empty: EmptyState(message: l.notificationsEmpty, icon: Icons.notifications_none),
        itemBuilder: (context, n) => _NotificationTile(notification: n, onTap: () => _open(n)),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.notification, required this.onTap});

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final n = notification;
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      onTap: onTap,
      leading: Icon(
        n.unread ? Icons.circle : Icons.circle_outlined,
        size: 12,
        color: n.unread ? scheme.primary : scheme.outline,
      ),
      minLeadingWidth: 12,
      title: Text(n.title, style: TextStyle(fontWeight: n.unread ? FontWeight.w700 : FontWeight.w500)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (n.body.isNotEmpty) Text(n.body),
          Text(Fmt.dateTime(n.createdAt, context.lang), style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
