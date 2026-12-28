import 'package:go_router/go_router.dart';

import '../state/session.dart';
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
import 'shell.dart';

/// Paths that need a signed-in user. Tabs handle signed-out users themselves.
bool _needsUser(String path) =>
    path.startsWith('/pro') && !path.startsWith('/pros') ||
    path.startsWith('/bookings/') ||
    path.startsWith('/messages/') ||
    path.startsWith('/disputes/') ||
    path == '/notifications' ||
    RegExp(r'^/pros/[^/]+/book').hasMatch(path);

/// The app's routes mirror the web app's URLs, so notification links
/// (`data.path`) open the matching screen.
GoRouter buildRouter(Session session) {
  return GoRouter(
    refreshListenable: session,
    initialLocation: '/',
    redirect: (context, state) {
      final path = state.uri.path;
      final signedIn = session.isSignedIn;
      if (!signedIn && _needsUser(path)) {
        return Uri(path: '/login', queryParameters: {'next': state.uri.toString()}).toString();
      }
      if (signedIn && (path == '/login' || path == '/register')) {
        final next = state.uri.queryParameters['next'];
        return next != null && next.startsWith('/') ? next : '/';
      }
      final user = session.user;
      if (user != null && path.startsWith('/pro') && !path.startsWith('/pros')) {
        if (!user.isProvider && path != '/pro/onboarding') return '/pro/onboarding';
        if (user.isProvider && path == '/pro/onboarding') return '/pro';
      }
      return null;
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/', builder: (_, _) => const HomeScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/bookings', builder: (_, _) => const BookingsScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/messages', builder: (_, _) => const ConversationsScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/pro', builder: (_, _) => const DashboardScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/account', builder: (_, _) => const AccountScreen())],
          ),
        ],
      ),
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
      GoRoute(path: '/pro/onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: '/pro/bookings', builder: (_, _) => const ProBookingsScreen()),
      GoRoute(
        path: '/pro/bookings/:ref',
        builder: (_, state) => BookingDetailScreen(reference: state.pathParameters['ref']!, asProvider: true),
      ),
      GoRoute(path: '/pro/services', builder: (_, _) => const ServicesScreen()),
      GoRoute(path: '/pro/availability', builder: (_, _) => const AvailabilityScreen()),
      GoRoute(path: '/pro/profile', builder: (_, _) => const ProProfileScreen()),
      GoRoute(path: '/pro/earnings', builder: (_, _) => const EarningsScreen()),
      GoRoute(path: '/pro/reviews', builder: (_, _) => const ProReviewsScreen()),
    ],
  );
}
