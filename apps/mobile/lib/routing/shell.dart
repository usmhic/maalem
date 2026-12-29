import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../state/scope.dart';
import '../ui/l10n.dart';
import '../ui/layout.dart';
import '../ui/tabs.dart';
import '../ui/widgets/adaptive.dart';

export '../ui/tabs.dart';

/// Navigation between the main tabs, with what waits behind them: below the screen on phones, at its side
/// on tablets and phones on their side.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.shell, required this.tabs});

  final StatefulNavigationShell shell;
  final AppTabs tabs;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  Waiting _waiting = (messages: 0, requests: 0);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(const Duration(seconds: 60), (_) => _count());
    WidgetsBinding.instance.addPostFrameCallback((_) => _count());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _count();
  }

  Future<void> _count() async {
    if (!mounted || !context.session.isSignedIn) return;
    try {
      final waiting = await widget.tabs.count(context.api);
      if (mounted) setState(() => _waiting = waiting);
    } on Exception {
      // Badges are best effort.
    }
  }

  void _open(int index) {
    Haptics.select();
    widget.shell.goBranch(index, initialLocation: index == widget.shell.currentIndex);
    _count();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final session = context.session;
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) {
        final tabs = [
          for (final tab in widget.tabs.items)
            _Tab(tab, tab.label(l), session.isSignedIn ? tab.waiting?.call(_waiting) ?? 0 : 0),
        ];
        final index = widget.shell.currentIndex;
        final scheme = Theme.of(context).colorScheme;
        final window = MediaQuery.sizeOf(context);
        if (Layout.sideTabs(window)) {
          return Scaffold(
            body: Row(
              children: [
                _SideTabs(tabs: tabs, index: index, onOpen: _open, short: Layout.short(window)),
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
                  onTap: _open,
                  activeColor: scheme.primary,
                  items: [
                    for (final tab in tabs)
                      BottomNavigationBarItem(
                        icon: tab.icon(tab.of.apple),
                        activeIcon: tab.icon(tab.of.appleSelected),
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
                  onDestinationSelected: _open,
                  destinations: [
                    for (final tab in tabs)
                      NavigationDestination(
                        icon: tab.icon(tab.of.material),
                        selectedIcon: tab.icon(tab.of.materialSelected),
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
            icon: tab.icon(apple ? tab.of.apple : tab.of.material),
            selectedIcon: tab.icon(apple ? tab.of.appleSelected : tab.of.materialSelected),
            label: Text(tab.label),
            padding: EdgeInsets.symmetric(vertical: short ? 0 : 4),
          ),
      ],
    );
  }
}

/// A tab as it is shown now: its name in the reader's language, and how many things wait behind it.
class _Tab {
  const _Tab(this.of, this.label, this.waiting);

  final AppTab of;
  final String label;
  final int waiting;

  Widget icon(IconData data) => Badge(isLabelVisible: waiting > 0, label: Text('$waiting'), child: Icon(data));
}
