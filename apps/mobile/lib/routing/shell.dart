import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../state/scope.dart';
import '../ui/l10n.dart';
import '../ui/layout.dart';
import '../ui/widgets/adaptive.dart';

/// Navigation between the main tabs, with unread-message badges: below the screen on phones, at its side
/// on tablets and phones on their side.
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
        final window = MediaQuery.sizeOf(context);
        if (Layout.sideTabs(window)) {
          return Scaffold(
            body: Row(
              children: [
                _SideTabs(tabs: tabs, index: index, onOpen: open, short: Layout.short(window)),
                const VerticalDivider(width: 1),
                Expanded(
                  // The tabs already keep this side clear of the camera.
                  child: MediaQuery.removePadding(
                    context: context,
                    removeLeft: Directionality.of(context) == TextDirection.ltr,
                    removeRight: Directionality.of(context) == TextDirection.rtl,
                    child: widget.shell,
                  ),
                ),
              ],
            ),
          );
        }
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
                  // Five tabs on a small phone leave little room for long words.
                  labelTextStyle: window.width / tabs.length < 76
                      ? WidgetStateProperty.resolveWith(
                          (states) =>
                              Theme.of(context).navigationBarTheme.labelTextStyle!
                                  .resolve(states)!
                                  .copyWith(fontSize: 10.5),
                        )
                      : null,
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

/// The tabs at the side of a tablet or of a phone on its side, below the logo.
class _SideTabs extends StatelessWidget {
  const _SideTabs({required this.tabs, required this.index, required this.onOpen, required this.short});

  final List<_Tab> tabs;
  final int index;
  final ValueChanged<int> onOpen;
  final bool short;

  @override
  Widget build(BuildContext context) {
    final apple = isApple(context);
    return NavigationRail(
      selectedIndex: index,
      onDestinationSelected: onOpen,
      scrollable: true,
      minWidth: 96,
      labelType: NavigationRailLabelType.all,
      leading: short
          ? null
          : Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Image.asset('assets/brand/icon.png', width: 44, height: 44, excludeFromSemantics: true),
            ),
      destinations: [
        for (final tab in tabs)
          NavigationRailDestination(
            icon: tab.icon(apple ? tab.apple : tab.material),
            selectedIcon: tab.icon(apple ? tab.appleSelected : tab.materialSelected),
            label: Text(tab.label),
            padding: EdgeInsets.symmetric(vertical: short ? 0 : 4),
          ),
      ],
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
