import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../state/session.dart';
import '../state/view.dart';
import '../ui/paths.dart';
import '../ui/screens/account_screen.dart';
import '../ui/screens/auth/forgot_password_screen.dart';
import '../ui/screens/auth/login_screen.dart';
import '../ui/screens/auth/register_screen.dart';
import '../ui/screens/book_screen.dart';
import '../ui/screens/booking/booking_detail_screen.dart';
import '../ui/screens/bookings_screen.dart';
import '../ui/screens/conversation_screen.dart';
import '../ui/screens/conversations_screen.dart';
import '../ui/screens/dispute_screen.dart';
import '../ui/screens/home_screen.dart';
import '../ui/screens/notifications_screen.dart';
import '../ui/screens/pro/availability_screen.dart';
import '../ui/screens/pro/dashboard_screen.dart';
import '../ui/screens/pro/earnings_screen.dart';
import '../ui/screens/pro/onboarding_screen.dart';
import '../ui/screens/pro/pro_bookings_screen.dart';
import '../ui/screens/pro/profile_screen.dart';
import '../ui/screens/pro/reviews_screen.dart';
import '../ui/screens/pro/services_screen.dart';
import '../ui/screens/provider_screen.dart';
import '../ui/screens/search_screen.dart';
import '../ui/screens/welcome_screen.dart';
import 'shell.dart';

/// The customers' tabs, each with the professionals' tab that does the same.
const _twins = {'/': '/pro', '/bookings': '/pro/bookings', '/messages': '/pro/messages', '/account': '/pro/account'};

/// The professionals' pages, as opposed to `/pros`, the pages about them.
bool _isPro(String path) => path == '/pro' || path.startsWith('/pro/');

/// Paths that need a signed-in user. Tabs handle signed-out users themselves.
bool _needsUser(String path) =>
    _isPro(path) ||
    path.startsWith('/bookings/') ||
    path.startsWith('/messages/') ||
    path.startsWith('/disputes/') ||
    path == '/notifications' ||
    RegExp(r'^/pros/[^/]+/book').hasMatch(path);

/// The page someone gets instead of the one at [path], or null when it is theirs to see.
String? _instead(String path, Session session, AppView view) {
  if (view == AppView.welcome) return path == '/' ? '/welcome' : null;
  if (path == '/welcome') return '/';
  if (view == AppView.pro) return _twins[path] ?? (path == onboardingPath ? '/pro' : null);
  if (!_isPro(path)) return null;
  if (!session.user!.isProvider) return path == onboardingPath ? null : onboardingPath;
  // A professional looking around as a customer: their other pages open on top, their tabs do not.
  if (path == '/pro/earnings' || path == onboardingPath) return '/';
  for (final MapEntry(key: customer, value: pro) in _twins.entries) {
    if (path == pro) return customer;
  }
  return null;
}

/// The app's routes mirror the web app's URLs, so notification links
/// (`data.path`) open the matching screen.
GoRouter buildRouter(Session session, ViewController view) {
  StatefulShellRoute shell(AppTabs tabs, List<Widget> screens) => StatefulShellRoute.indexedStack(
    builder: (context, state, shell) => AppShell(shell: shell, tabs: tabs),
    branches: [
      for (final (i, tab) in tabs.items.indexed)
        StatefulShellBranch(
          routes: [GoRoute(path: tab.path, builder: (_, _) => screens[i])],
        ),
    ],
  );

  return GoRouter(
    refreshListenable: Listenable.merge([session, view]),
    initialLocation: '/',
    redirect: (context, state) {
      final path = state.uri.path;
      // On the web both sides have a page of their own for these; here it is one page.
      if (path == '/pro/notifications' || path.startsWith('/pro/messages/') || path.startsWith('/pro/disputes/')) {
        return state.uri.replace(path: path.substring('/pro'.length)).toString();
      }
      if (!session.isSignedIn && path == '/pro/account') return '/account'; // Just signed out.
      if (!session.isSignedIn && _needsUser(path)) {
        final next = state.uri.toString();
        return path == onboardingPath ? registerPath(next) : loginPath(next);
      }
      if (session.isSignedIn && (path == '/login' || path == '/register')) {
        return destinationAfterSignIn(state.uri.queryParameters['next']);
      }
      return _instead(path, session, view.current);
    },
    routes: [
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
      shell(customerTabs, const [HomeScreen(), BookingsScreen(), ConversationsScreen(), AccountScreen()]),
      shell(proTabs, const [
        DashboardScreen(),
        ProBookingsScreen(),
        ConversationsScreen(asProvider: true),
        EarningsScreen(),
        AccountScreen(),
      ]),
      GoRoute(
        path: '/pros',
        builder: (_, state) => SearchScreen(
          initialQuery: state.uri.queryParameters['q'],
          initialCity: state.uri.queryParameters['city'],
          initialCategory: state.uri.queryParameters['category'],
        ),
      ),
      GoRoute(
        path: '/pros/:slug',
        builder: (_, state) => ProviderScreen(slug: state.pathParameters['slug']!),
        routes: [
          GoRoute(
            path: 'book',
            builder: (_, state) => BookScreen(
              slug: state.pathParameters['slug']!,
              kind: state.uri.queryParameters['kind'] == 'consultation' ? 'consultation' : 'service',
              serviceId: int.tryParse(state.uri.queryParameters['service'] ?? ''),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/login',
        builder: (_, state) => LoginScreen(next: state.uri.queryParameters['next']),
      ),
      GoRoute(path: '/forgot-password', builder: (_, _) => const ForgotPasswordScreen()),
      GoRoute(
        path: '/register',
        builder: (_, state) => RegisterScreen(next: state.uri.queryParameters['next']),
      ),
      GoRoute(
        path: '/bookings/:ref',
        builder: (_, state) => BookingDetailScreen(reference: state.pathParameters['ref']!),
      ),
      GoRoute(
        path: '/messages/:id',
        builder: (_, state) => ConversationScreen(id: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/disputes/:id',
        builder: (_, state) => DisputeScreen(id: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(path: '/notifications', builder: (_, _) => const NotificationsScreen()),
      GoRoute(path: onboardingPath, builder: (_, _) => const OnboardingScreen()),
      GoRoute(
        path: '/pro/bookings/:ref',
        builder: (_, state) => BookingDetailScreen(reference: state.pathParameters['ref']!, asProvider: true),
      ),
      GoRoute(path: '/pro/services', builder: (_, _) => const ServicesScreen()),
      GoRoute(path: '/pro/availability', builder: (_, _) => const AvailabilityScreen()),
      GoRoute(path: '/pro/profile', builder: (_, _) => const ProProfileScreen()),
      GoRoute(path: '/pro/reviews', builder: (_, _) => const ProReviewsScreen()),
    ],
  );
}
