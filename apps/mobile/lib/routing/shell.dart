import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../state/scope.dart';
import '../ui/l10n.dart';
import '../ui/widgets/adaptive.dart';

/// Bottom navigation around the main tabs, with unread-message badges.
///
/// Branch indexes: 0 home, 1 bookings, 2 messages, 3 professional area, 4 account.
/// The professional tab is only shown to professionals.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  int _unreadMessages = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(const Duration(seconds: 60), (_) => _refreshBadges());
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshBadges());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshBadges();
  }

  Future<void> _refreshBadges() async {
    if (!mounted || !context.session.isSignedIn) return;
    try {
      final unread = await context.api.unreadMessages();
      if (mounted) setState(() => _unreadMessages = unread);
    } on Exception {
      // Badges are best effort.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final session = context.session;
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) {
        final isPro = session.user?.isProvider ?? false;
        final branches = [0, 1, 2, if (isPro) 3, 4];
        final current = branches.indexOf(widget.shell.currentIndex);
        void open(int i) {
          Haptics.select();
          widget.shell.goBranch(branches[i], initialLocation: branches[i] == widget.shell.currentIndex);
          _refreshBadges();
        }

        final tabs = [
          _Tab(l.appTabExplore, Icons.search_outlined, Icons.search, CupertinoIcons.search, CupertinoIcons.search),
          _Tab(
            l.navBookings,
            Icons.event_note_outlined,
            Icons.event_note,
            CupertinoIcons.calendar,
            CupertinoIcons.calendar,
          ),
          _Tab(
            l.navMessages,
            Icons.chat_bubble_outline,
            Icons.chat_bubble,
            CupertinoIcons.chat_bubble,
            CupertinoIcons.chat_bubble_fill,
            unread: _unreadMessages,
          ),
          if (isPro)
            _Tab(
              l.appTabPro,
              Icons.handyman_outlined,
              Icons.handyman,
              CupertinoIcons.hammer,
              CupertinoIcons.hammer_fill,
            ),
          _Tab(l.appTabAccount, Icons.person_outline, Icons.person, CupertinoIcons.person, CupertinoIcons.person_fill),
        ];
        final index = current < 0 ? 0 : current;
        final scheme = Theme.of(context).colorScheme;
        return Scaffold(
          body: widget.shell,
          bottomNavigationBar: isApple(context)
              ? CupertinoTabBar(
                  currentIndex: index,
                  onTap: open,
                  activeColor: scheme.primary,
                  items: [
                    for (final tab in tabs)
                      BottomNavigationBarItem(
                        icon: tab.icon(tab.apple),
                        activeIcon: tab.icon(tab.appleSelected),
                        label: tab.label,
                      ),
                  ],
                )
              : NavigationBar(
                  selectedIndex: index,
                  onDestinationSelected: open,
                  destinations: [
                    for (final tab in tabs)
                      NavigationDestination(
                        icon: tab.icon(tab.material),
                        selectedIcon: tab.icon(tab.materialSelected),
                        label: tab.label,
                      ),
                  ],
                ),
        );
      },
    );
  }
}

/// A tab with its icon on each platform, and how many things wait behind it.
class _Tab {
  const _Tab(this.label, this.material, this.materialSelected, this.apple, this.appleSelected, {this.unread = 0});

  final String label;
  final IconData material;
  final IconData materialSelected;
  final IconData apple;
  final IconData appleSelected;
  final int unread;

  Widget icon(IconData data) => Badge(isLabelVisible: unread > 0, label: Text('$unread'), child: Icon(data));
}
