import 'package:flutter_test/flutter_test.dart';
import 'package:maalem/api/models.dart';

import 'support/fake_backend.dart';

/// Every fixture is a real API response, so parsing them checks the app against the API's shapes.
void main() {
  Json obj(String name) => fixture(name)! as Json;
  List<Json> list(String name) => (fixture(name)! as List<Object?>).cast<Json>();

  test('catalogue', () {
    final settings = AppSettings.fromJson(obj('config'));
    expect(settings.currency, 'MAD');
    expect(settings.gateways.single.slug, 'sandbox');
    expect(list('categories').map(Category.fromJson), isNotEmpty);
    expect(list('districts').map(Place.fromJson), isNotEmpty);
  });

  test('providers', () {
    final page = Paged.fromJson(obj('providers'), ProviderCard.fromJson);
    expect(page.count, 8);
    expect(page.items.first.city.slug, 'tanger');

    final provider = ProviderDetail.fromJson(obj('provider'));
    expect(provider.services, isNotEmpty);
    expect(provider.availability, isNotEmpty);
    expect(provider.ratingCount, 1);

    final reviews = Paged.fromJson(obj('provider_reviews'), Review.fromJson);
    expect(reviews.items.single.providerReply, isNotEmpty);
  });

  test('accounts', () {
    expect(Me.fromJson(obj('me_customer')).isProvider, isFalse);
    final pro = Me.fromJson(obj('me_provider'));
    expect(pro.isProvider, isTrue);
    expect(pro.providerSlug, 'youssef-plomberie');
  });

  test('bookings', () {
    final active = Paged.fromJson(obj('bookings_active'), BookingSummary.fromJson);
    expect(active.items.map((b) => b.status), containsAll(['awaiting_payment', 'confirmed']));

    final toPay = BookingDetail.fromJson(obj('booking_awaiting_payment'));
    expect(toPay.viewerRole, 'customer');
    expect(toPay.can('pay'), isTrue);
    expect(toPay.fees.totalAmount, greaterThan(toPay.fees.baseAmount!));
    expect(toPay.events, isNotEmpty);

    final done = BookingDetail.fromJson(obj('booking_completed'));
    expect(done.status, 'completed');
    expect(done.can('review'), isFalse, reason: 'the demo booking is already reviewed');

    final pending = BookingDetail.fromJson(obj('pro_booking_pending'));
    expect(pending.viewerRole, 'provider');
    expect(pending.actions, containsAll(['accept', 'decline']));
    expect(pending.providerNet, isNotNull);
  });

  test('messages and notifications', () {
    final conversations = list('conversations').map(Conversation.fromJson).toList();
    expect(conversations.where((c) => c.lastMessage != null), isNotEmpty);
    final messages = list('messages').map(Message.fromJson).toList();
    expect(messages.where((m) => m.mine), hasLength(1));
    final notifications = Paged.fromJson(obj('notifications'), AppNotification.fromJson);
    expect(notifications.items, isNotEmpty);
    expect(notifications.items.where((n) => n.data['path'] != null), isNotEmpty);
  });

  test('professional area', () {
    final dashboard = Dashboard.fromJson(obj('pro_dashboard'));
    expect(dashboard.pendingRequests, 1);
    expect(dashboard.checklist.keys, contains('payout_account'));
    final profile = ProviderDetail.fromJson(obj('pro_profile'));
    expect(profile.status, 'approved');
    expect(profile.allServices, isNotEmpty);
    expect(list('pro_services').map(Service.fromJson), isNotEmpty);
    expect(list('pro_availability').map(AvailabilityRule.fromJson).first.startTime, matches(RegExp(r'^\d\d:\d\d$')));
    expect(list('pro_time_off').map(TimeOff.fromJson), isEmpty);
    final summary = EarningsSummary.fromJson(obj('pro_earnings_summary'));
    expect(summary.available, greaterThan(0));
    expect(Paged.fromJson(obj('pro_earnings'), Earning.fromJson).items.single.status, 'available');
    expect(Paged.fromJson(obj('pro_payouts'), Payout.fromJson).items, isEmpty);
    expect(Paged.fromJson(obj('pro_reviews'), Review.fromJson).items.single.rating, 5);
  });
}
