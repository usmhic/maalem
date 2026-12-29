import 'client.dart';
import 'models.dart';
import 'token_store.dart';

/// Typed access to the Maalem API endpoints used by the mobile app.
class MaalemApi {
  MaalemApi(this.client);

  final ApiClient client;

  // --- Authentication ----------------------------------------------------------

  Future<Me> login(String email, String password) async {
    final data = await client.post('/auth/login', body: {'email': email, 'password': password}) as Json;
    return _session(data);
  }

  Future<Me> register({
    required String fullName,
    required String email,
    required String password,
    String phone = '',
    String language = 'fr',
    String? city,
  }) async {
    final data = await client.post(
      '/auth/register',
      body: {
        'full_name': fullName,
        'email': email,
        'password': password,
        'phone': phone,
        'preferred_language': language,
        'city': ?city,
      },
    ) as Json;
    return _session(data);
  }

  /// Emails a link to choose a new password, if [email] has an account.
  Future<void> forgotPassword(String email) => client.post('/auth/password/forgot', body: {'email': email});

  Future<Me> _session(Json data) async {
    await client.tokens.write(TokenPair.fromJson(data));
    return Me.fromJson(data['user'] as Json);
  }

  Future<void> logout() async {
    final tokens = await client.tokens.read();
    try {
      if (tokens != null) await client.post('/auth/logout', body: {'refresh_token': tokens.refreshToken});
    } on ApiException {
      // Signing out locally must always succeed.
    } finally {
      await client.tokens.clear();
    }
  }

  Future<void> logoutAll() async {
    await client.post('/me/logout-all');
    await client.tokens.clear();
  }

  Future<Me> me() async => Me.fromJson(await client.get('/me') as Json);

  Future<Me> updateMe({String? fullName, String? phone, String? language}) async {
    final data = await client.patch(
      '/me',
      body: {'full_name': ?fullName, 'phone': ?phone, 'preferred_language': ?language},
    ) as Json;
    return Me.fromJson(data);
  }

  Future<void> changePassword(String current, String next) =>
      client.post('/me/password', body: {'current_password': current, 'new_password': next});

  Future<void> deleteAccount() async {
    await client.delete('/me');
    await client.tokens.clear();
  }

  // --- Catalogue -----------------------------------------------------------------

  Future<AppSettings> settings() async => AppSettings.fromJson(await client.get('/config') as Json);

  Future<List<Category>> categories() async =>
      (await client.get('/categories') as List<dynamic>).map((e) => Category.fromJson(e as Json)).toList();

  Future<List<Place>> cities() async =>
      (await client.get('/cities') as List<dynamic>).map((e) => Place.fromJson(e as Json)).toList();

  Future<List<Place>> districts(String city) async =>
      (await client.get('/cities/$city/districts') as List<dynamic>).map((e) => Place.fromJson(e as Json)).toList();

  Future<Paged<ProviderCard>> providers({
    String? q,
    String? city,
    String? category,
    String? district,
    String sort = 'recommended',
    bool? consultations,
    bool? verified,
    int page = 1,
  }) async {
    final data = await client.get(
      '/providers',
      query: {
        'q': q,
        'city': city,
        'category': category,
        'district': district,
        'sort': sort,
        'consultations': consultations == true ? 'true' : null,
        'verified': verified == true ? 'true' : null,
        'page': page,
      },
    ) as Json;
    return Paged.fromJson(data, ProviderCard.fromJson);
  }

  Future<ProviderDetail> provider(String slug) async =>
      ProviderDetail.fromJson(await client.get('/providers/$slug') as Json);

  Future<Paged<Review>> providerReviews(String slug, {int page = 1}) async =>
      Paged.fromJson(await client.get('/providers/$slug/reviews', query: {'page': page}) as Json, Review.fromJson);

  Future<List<SlotDay>> availability(
    String slug, {
    required String kind,
    int? serviceId,
    int quantity = 1,
    String? start,
    int days = 7,
  }) async {
    final data = await client.get(
      '/providers/$slug/availability',
      query: {'kind': kind, 'service_id': serviceId, 'quantity': quantity, 'start': start, 'days': days},
    ) as List<dynamic>;
    return data.map((e) => SlotDay.fromJson(e as Json)).toList();
  }

  // --- Bookings (customer) --------------------------------------------------------

  Future<Estimate> estimate(Json draft) async =>
      Estimate.fromJson(await client.post('/bookings/estimate', body: draft) as Json);

  Future<BookingDetail> createBooking(Json request) async =>
      BookingDetail.fromJson(await client.post('/bookings', body: request) as Json);

  Future<Paged<BookingSummary>> bookings({String scope = 'active', int page = 1}) async => Paged.fromJson(
    await client.get('/bookings', query: {'scope': scope, 'page': page}) as Json,
    BookingSummary.fromJson,
  );

  /// A booking as seen by its customer or, with [asProvider], by its professional.
  Future<BookingDetail> booking(String reference, {bool asProvider = false}) async => BookingDetail.fromJson(
    await client.get(asProvider ? '/pro/bookings/$reference' : '/bookings/$reference') as Json,
  );

  Future<void> cancelBooking(String reference, String reason) =>
      client.post('/bookings/$reference/cancel', body: {'reason': reason});

  Future<Checkout> pay(String reference, {String? gateway}) async =>
      Checkout.fromJson(await client.post('/bookings/$reference/pay', body: {'gateway': gateway}) as Json);

  Future<void> confirmCompletion(String reference) => client.post('/bookings/$reference/confirm-completion');

  Future<void> review(String reference, int rating, String comment) =>
      client.post('/bookings/$reference/review', body: {'rating': rating, 'comment': comment});

  Future<Dispute> openDispute(String reference, String reason, String description) async => Dispute.fromJson(
    await client.post('/bookings/$reference/dispute', body: {'reason': reason, 'description': description}) as Json,
  );

  Future<BookingDetail> acceptQuote(int quoteId, String scheduledStart) async => BookingDetail.fromJson(
    await client.post('/quotes/$quoteId/accept', body: {'scheduled_start': scheduledStart}) as Json,
  );

  Future<void> declineQuote(int quoteId) => client.post('/quotes/$quoteId/decline');

  // --- Disputes ---------------------------------------------------------------------

  Future<Dispute> dispute(int id) async => Dispute.fromJson(await client.get('/disputes/$id') as Json);

  Future<void> postDisputeMessage(int id, String body) => client.post('/disputes/$id/messages', body: {'body': body});

  // --- Messages ------------------------------------------------------------------------

  Future<List<Conversation>> conversations() async =>
      (await client.get('/conversations') as List<dynamic>).map((e) => Conversation.fromJson(e as Json)).toList();

  Future<Conversation> conversation(int id) async =>
      Conversation.fromJson(await client.get('/conversations/$id') as Json);

  Future<Conversation> startConversation(String providerSlug, String body) async => Conversation.fromJson(
    await client.post('/conversations', body: {'provider': providerSlug, 'body': body}) as Json,
  );

  Future<List<Message>> messages(int conversationId, {int? before}) async =>
      (await client.get('/conversations/$conversationId/messages', query: {'before': before}) as List<dynamic>)
          .map((e) => Message.fromJson(e as Json))
          .toList();

  Future<Message> sendMessage(int conversationId, String body) async =>
      Message.fromJson(await client.post('/conversations/$conversationId/messages', body: {'body': body}) as Json);

  Future<void> markConversationRead(int conversationId) => client.post('/conversations/$conversationId/read');

  /// Unread messages of the user as a customer, or as a professional.
  Future<int> unreadMessages({required bool asProvider}) async {
    final query = {'role': asProvider ? 'provider' : 'customer'};
    return (await client.get('/conversations/unread-count', query: query) as Json)['unread'] as int;
  }

  // --- Notifications -------------------------------------------------------------------

  Future<Paged<AppNotification>> notifications({int page = 1}) async =>
      Paged.fromJson(await client.get('/notifications', query: {'page': page}) as Json, AppNotification.fromJson);

  Future<int> unreadNotifications() async =>
      ((await client.get('/notifications/unread-count') as Json)['unread'] as int);

  Future<void> markNotificationRead(int id) => client.post('/notifications/$id/read');

  Future<void> markAllNotificationsRead() => client.post('/notifications/read-all');

  Future<void> registerDevice(String platform, String token) =>
      client.post('/notifications/devices', body: {'platform': platform, 'token': token});

  // --- Professional area ------------------------------------------------------------------

  Future<Dashboard> dashboard() async => Dashboard.fromJson(await client.get('/pro/dashboard') as Json);

  Future<ProviderDetail> myProfile() async => ProviderDetail.fromJson(await client.get('/pro/profile') as Json);

  /// Send a refused profile to the team again.
  Future<void> submitProfile() => client.post('/pro/profile/submit');

  Future<ProviderDetail> createProfile(Json profile) async =>
      ProviderDetail.fromJson(await client.post('/pro/profile', body: profile) as Json);

  Future<ProviderDetail> updateProfile(Json changes) async =>
      ProviderDetail.fromJson(await client.patch('/pro/profile', body: changes) as Json);

  Future<ProviderDetail> uploadAvatar(List<int> bytes, String filename) async => ProviderDetail.fromJson(
    await client.upload('/pro/profile/avatar', field: 'image', bytes: bytes, filename: filename) as Json,
  );

  Future<Portfolio> addPortfolioImage(List<int> bytes, String filename, {String caption = ''}) async =>
      Portfolio.fromJson(
        await client.upload(
          '/pro/portfolio',
          field: 'image',
          bytes: bytes,
          filename: filename,
          fields: {'caption': caption},
        ) as Json,
      );

  Future<void> deletePortfolioImage(int id) => client.delete('/pro/portfolio/$id');

  Future<Paged<BookingSummary>> proBookings({String scope = 'active', String? status, int page = 1}) async =>
      Paged.fromJson(
        await client.get('/pro/bookings', query: {'scope': scope, 'status': status, 'page': page}) as Json,
        BookingSummary.fromJson,
      );

  Future<void> proAccept(String reference, {int? amount, String note = ''}) =>
      client.post('/pro/bookings/$reference/accept', body: {'amount': amount, 'note': note});

  Future<void> proDecline(String reference, String reason) =>
      client.post('/pro/bookings/$reference/decline', body: {'reason': reason});

  Future<void> proStart(String reference) => client.post('/pro/bookings/$reference/start');

  Future<void> proComplete(String reference, String note) =>
      client.post('/pro/bookings/$reference/complete', body: {'note': note});

  Future<void> proQuote(
    String reference, {
    required String title,
    required int amount,
    String description = '',
    int durationMinutes = 60,
    int validDays = 7,
  }) => client.post(
    '/pro/bookings/$reference/quotes',
    body: {
      'title': title,
      'amount': amount,
      'description': description,
      'estimated_duration_minutes': durationMinutes,
      'valid_days': validDays,
    },
  );

  Future<List<Service>> myServices() async =>
      (await client.get('/pro/services') as List<dynamic>).map((e) => Service.fromJson(e as Json)).toList();

  Future<Service> createService(Json service) async =>
      Service.fromJson(await client.post('/pro/services', body: service) as Json);

  Future<Service> updateService(int id, Json changes) async =>
      Service.fromJson(await client.patch('/pro/services/$id', body: changes) as Json);

  Future<void> deleteService(int id) => client.delete('/pro/services/$id');

  Future<List<AvailabilityRule>> myAvailability() async => (await client.get('/pro/availability') as List<dynamic>)
      .map((e) => AvailabilityRule.fromJson(e as Json))
      .toList();

  Future<void> saveAvailability(List<AvailabilityRule> rules) =>
      client.put('/pro/availability', body: {'rules': rules.map((r) => r.toJson()).toList()});

  Future<List<TimeOff>> timeOff() async =>
      (await client.get('/pro/time-off') as List<dynamic>).map((e) => TimeOff.fromJson(e as Json)).toList();

  /// [startsAt] and [endsAt] are ISO 8601 strings with an offset (see `Fmt.isoInMorocco`).
  Future<void> addTimeOff(String startsAt, String endsAt, String reason) =>
      client.post('/pro/time-off', body: {'starts_at': startsAt, 'ends_at': endsAt, 'reason': reason});

  Future<void> deleteTimeOff(int id) => client.delete('/pro/time-off/$id');

  Future<EarningsSummary> earningsSummary() async =>
      EarningsSummary.fromJson(await client.get('/pro/earnings/summary') as Json);

  Future<Paged<Earning>> earnings({int page = 1}) async =>
      Paged.fromJson(await client.get('/pro/earnings', query: {'page': page}) as Json, Earning.fromJson);

  Future<Paged<Payout>> payouts({int page = 1}) async =>
      Paged.fromJson(await client.get('/pro/payouts', query: {'page': page}) as Json, Payout.fromJson);

  Future<void> requestPayout() => client.post('/pro/payouts');

  Future<Paged<Review>> receivedReviews({int page = 1}) async =>
      Paged.fromJson(await client.get('/pro/reviews', query: {'page': page}) as Json, Review.fromJson);

  Future<void> replyToReview(int id, String reply) => client.post('/pro/reviews/$id/reply', body: {'reply': reply});
}
