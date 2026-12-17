import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../api/models.dart';

import '../../state/scope.dart';
import '../l10n.dart';
import '../widgets/booking_tile.dart';
import '../widgets/common.dart';
import '../widgets/paged_list.dart';
import '../widgets/sign_in_prompt.dart';

/// The customer's bookings: current ones and history.
class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(listenable: context.session, builder: (context, _) => _build(context));
  }

  Widget _build(BuildContext context) {
    final l = context.l;
    final session = context.session;
    if (!session.isSignedIn) {
      return Scaffold(
        appBar: AppBar(title: Text(l.bookingsTitle)),
        body: SignInPrompt(message: l.appSignInToBook, next: '/bookings', icon: Icons.event_note_outlined),
      );
    }
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.bookingsTitle),
          bottom: TabBar(
            tabs: [
              Tab(text: l.bookingsActive),
              Tab(text: l.bookingsPast),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            for (final scope in ['active', 'past'])
              PagedList<BookingSummary>(
                key: PageStorageKey(scope),
                load: (page) => context.api.bookings(scope: scope, page: page),
                itemBuilder: (context, b) => BookingTile(booking: b),
                empty: EmptyState(
                  message: l.bookingsEmpty,
                  icon: Icons.event_available_outlined,
                  action: scope == 'active'
                      ? FilledButton(onPressed: () => context.push('/pros'), child: Text(l.navSearch))
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
