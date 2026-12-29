import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../api/maalem_api.dart';
import '../state/scope.dart';
import '../state/view.dart';
import 'l10n.dart';

/// What waits behind the tabs of someone signed in.
typedef Waiting = ({int messages, int requests});

/// A tab, with its icon on each platform.
class AppTab {
  const AppTab(
    this.path,
    this.label,
    this.material,
    this.materialSelected,
    this.apple,
    this.appleSelected, {
    this.waiting,
  });

  final String path;

  final String Function(AppLocalizations l) label;
  final IconData material;
  final IconData materialSelected;
  final IconData apple;
  final IconData appleSelected;

  /// How many things wait there, if that is something the tab shows.
  final int Function(Waiting waiting)? waiting;
}

/// The tabs of one version of the app, and how to count what waits behind them.
class AppTabs {
  const AppTabs(this.items, this.count);

  final List<AppTab> items;
  final Future<Waiting> Function(MaalemApi api) count;
}

AppTab _messages(String path) => AppTab(
  path,
  (l) => l.navMessages,
  Icons.chat_bubble_outline,
  Icons.chat_bubble,
  CupertinoIcons.chat_bubble,
  CupertinoIcons.chat_bubble_fill,
  waiting: (waiting) => waiting.messages,
);

AppTab _account(String path) => AppTab(
  path,
  (l) => l.appTabAccount,
  Icons.person_outline,
  Icons.person,
  CupertinoIcons.person,
  CupertinoIcons.person_fill,
);

final customerTabs = AppTabs([
  AppTab(
    '/',
    (l) => l.appTabExplore,
    Icons.search_outlined,
    Icons.search,
    CupertinoIcons.search,
    CupertinoIcons.search,
  ),
  AppTab(
    '/bookings',
    (l) => l.navBookings,
    Icons.event_note_outlined,
    Icons.event_note,
    CupertinoIcons.calendar,
    CupertinoIcons.calendar,
  ),
  _messages('/messages'),
  _account('/account'),
], (api) async => (messages: await api.unreadMessages(asProvider: false), requests: 0));

final proTabs = AppTabs(
  [
    AppTab(
      '/pro',
      (l) => l.appTabHome,
      Icons.dashboard_outlined,
      Icons.dashboard,
      CupertinoIcons.house,
      CupertinoIcons.house_fill,
    ),
    AppTab(
      '/pro/bookings',
      (l) => l.proBookings,
      Icons.inbox_outlined,
      Icons.inbox,
      CupertinoIcons.tray,
      CupertinoIcons.tray_fill,
      waiting: (waiting) => waiting.requests,
    ),
    _messages('/pro/messages'),
    AppTab(
      '/pro/earnings',
      (l) => l.proEarnings,
      Icons.account_balance_wallet_outlined,
      Icons.account_balance_wallet,
      CupertinoIcons.money_dollar_circle,
      CupertinoIcons.money_dollar_circle_fill,
    ),
    _account('/pro/account'),
  ],
  (api) async {
    final (messages, dashboard) = await (api.unreadMessages(asProvider: true), api.dashboard()).wait;
    return (messages: messages, requests: dashboard.pendingRequests);
  },
);

extension OpenPath on BuildContext {
  /// Opens a page: its tab when it has one, with the version of the app it belongs to, else on top of this one.
  Future<void> open(String path) async {
    final router = GoRouter.of(this);
    if (proTabs.items.any((tab) => tab.path == path)) {
      if (view.current != AppView.pro) await view.showPro();
      router.go(path);
    } else if (customerTabs.items.any((tab) => tab.path == path)) {
      router.go(path);
    } else {
      await router.push(path);
    }
  }
}
