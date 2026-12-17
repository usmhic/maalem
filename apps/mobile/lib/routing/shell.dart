import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../state/scope.dart';
import '../ui/l10n.dart';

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
        return Scaffold(
          body: widget.shell,
          bottomNavigationBar: NavigationBar(
            selectedIndex: current < 0 ? 0 : current,
            onDestinationSelected: (i) {
              widget.shell.goBranch(branches[i], initialLocation: branches[i] == widget.shell.currentIndex);
              _refreshBadges();
            },
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.search_outlined),
                selectedIcon: const Icon(Icons.search),
                label: l.appTabExplore,
              ),
              NavigationDestination(
                icon: const Icon(Icons.event_note_outlined),
                selectedIcon: const Icon(Icons.event_note),
                label: l.navBookings,
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: _unreadMessages > 0,
                  label: Text('$_unreadMessages'),
                  child: const Icon(Icons.chat_bubble_outline),
                ),
                selectedIcon: const Icon(Icons.chat_bubble),
                label: l.navMessages,
              ),
              if (isPro)
                NavigationDestination(
                  icon: const Icon(Icons.handyman_outlined),
                  selectedIcon: const Icon(Icons.handyman),
                  label: l.appTabPro,
                ),
              NavigationDestination(
                icon: const Icon(Icons.person_outline),
                selectedIcon: const Icon(Icons.person),
                label: l.appTabAccount,
              ),
            ],
          ),
        );
      },
    );
  }
}
