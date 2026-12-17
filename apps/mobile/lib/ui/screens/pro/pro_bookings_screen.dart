import 'package:material_ui/material_ui.dart';

import '../../../api/models.dart';

import '../../../state/scope.dart';
import '../../l10n.dart';
import '../../widgets/booking_tile.dart';
import '../../widgets/common.dart';
import '../../widgets/paged_list.dart';

/// Requests and jobs for the professional: new requests, current jobs, history.
class ProBookingsScreen extends StatelessWidget {
  const ProBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final tabs = [
      (l.proAreaFilterPending, 'active', 'pending'),
      (l.bookingsActive, 'active', null),
      (l.bookingsPast, 'past', null),
    ];
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.proBookings),
          bottom: TabBar(tabs: [for (final (label, _, _) in tabs) Tab(text: label)]),
        ),
        body: TabBarView(
          children: [
            for (final (label, scope, status) in tabs)
              PagedList<BookingSummary>(
                key: PageStorageKey(label),
                load: (page) => context.api.proBookings(scope: scope, status: status, page: page),
                itemBuilder: (context, b) => BookingTile(booking: b, asProvider: true),
                empty: EmptyState(message: l.bookingsEmpty, icon: Icons.event_available_outlined),
              ),
          ],
        ),
      ),
    );
  }
}
