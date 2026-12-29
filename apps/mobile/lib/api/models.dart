// Data returned by the Maalem API (see openapi/openapi.json).
//
// Amounts are integer centimes of Moroccan dirham (MAD). Date-times are parsed
// into UTC instants; the UI converts them to Moroccan time for display.

typedef Json = Map<String, dynamic>;

DateTime? _date(Object? value) => value == null ? null : DateTime.parse(value as String).toUtc();
DateTime _dateRequired(Object? value) => DateTime.parse(value as String).toUtc();
List<T> _list<T>(Object? value, T Function(Json) parse) =>
    (value as List<dynamic>? ?? const []).map((e) => parse(e as Json)).toList();
List<String> _strings(Object? value) => (value as List<dynamic>? ?? const []).map((e) => '$e').toList();

class Paged<T> {
  const Paged(this.count, this.items);

  factory Paged.fromJson(Json json, T Function(Json) parse) => Paged(json['count'] as int, _list(json['items'], parse));

  final int count;
  final List<T> items;
}

class Me {
  const Me({
    required this.id,
    required this.email,
    required this.fullName,
    required this.phone,
    required this.preferredLanguage,
    required this.roles,
    this.providerSlug,
    this.providerStatus,
    this.city,
  });

  factory Me.fromJson(Json json) => Me(
    id: json['id'] as int,
    email: json['email'] as String,
    fullName: json['full_name'] as String,
    phone: json['phone'] as String? ?? '',
    preferredLanguage: json['preferred_language'] as String? ?? 'fr',
    roles: _strings(json['roles']),
    providerSlug: json['provider_slug'] as String?,
    providerStatus: json['provider_status'] as String?,
    city: json['city'] as String?,
  );

  final int id;
  final String email;
  final String fullName;
  final String phone;
  final String preferredLanguage;
  final List<String> roles;
  final String? providerSlug;
  final String? providerStatus;
  final String? city;

  bool get isProvider => providerSlug != null;
  bool get isStaff => roles.contains('staff');
}

class Category {
  const Category({required this.slug, required this.name, required this.icon, this.description = ''});

  factory Category.fromJson(Json json) => Category(
    slug: json['slug'] as String,
    name: json['name'] as String,
    icon: json['icon'] as String? ?? '',
    description: json['description'] as String? ?? '',
  );

  final String slug;
  final String name;
  final String icon;
  final String description;
}

class Place {
  const Place({required this.slug, required this.name});

  factory Place.fromJson(Json json) => Place(slug: json['slug'] as String, name: json['name'] as String);

  final String slug;
  final String name;
}

class AppSettings {
  const AppSettings({
    required this.currency,
    required this.defaultCity,
    required this.payoutMinimumAmount,
    required this.gateways,
  });

  factory AppSettings.fromJson(Json json) => AppSettings(
    currency: json['currency'] as String,
    defaultCity: json['default_city'] as String,
    payoutMinimumAmount: json['payout_minimum_amount'] as int,
    gateways: _list(json['payment_gateways'], (g) => Place(slug: g['code'] as String, name: g['label'] as String)),
  );

  final String currency;
  final String defaultCity;
  final int payoutMinimumAmount;
  final List<Place> gateways;
}

class Service {
  const Service({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.pricingUnit,
    required this.priceAmount,
    required this.durationMinutes,
    required this.isActive,
  });

  factory Service.fromJson(Json json) => Service(
    id: json['id'] as int,
    title: json['title'] as String,
    description: json['description'] as String? ?? '',
    category: Category.fromJson(json['category'] as Json),
    pricingUnit: json['pricing_unit'] as String,
    priceAmount: json['price_amount'] as int?,
    durationMinutes: json['estimated_duration_minutes'] as int,
    isActive: json['is_active'] as bool? ?? true,
  );

  final int id;
  final String title;
  final String description;
  final Category category;
  final String pricingUnit;
  final int? priceAmount;
  final int durationMinutes;
  final bool isActive;

  bool get hasQuantity => pricingUnit == 'hourly' || pricingUnit == 'per_sqm';
}

class AvailabilityRule {
  const AvailabilityRule({required this.weekday, required this.startTime, required this.endTime});

  factory AvailabilityRule.fromJson(Json json) => AvailabilityRule(
    weekday: json['weekday'] as int,
    startTime: _hm(json['start_time'] as String),
    endTime: _hm(json['end_time'] as String),
  );

  /// 0 = Monday ... 6 = Sunday.
  final int weekday;

  /// "HH:MM".
  final String startTime;
  final String endTime;

  static String _hm(String value) => value.length >= 5 ? value.substring(0, 5) : value;

  Json toJson() => {'weekday': weekday, 'start_time': startTime, 'end_time': endTime};
}

class Portfolio {
  const Portfolio({required this.id, required this.caption, this.imageUrl});

  factory Portfolio.fromJson(Json json) => Portfolio(
    id: json['id'] as int,
    caption: json['caption'] as String? ?? '',
    imageUrl: json['image_url'] as String?,
  );

  final int id;
  final String caption;
  final String? imageUrl;
}

class ProviderCard {
  const ProviderCard({
    required this.slug,
    required this.displayName,
    required this.headline,
    required this.categories,
    required this.city,
    required this.ratingAvg,
    required this.ratingCount,
    required this.completedJobs,
    required this.yearsExperience,
    required this.isVerified,
    required this.acceptsConsultations,
    required this.consultationPrice,
    this.avatarUrl,
    this.startingPrice,
  });

  factory ProviderCard.fromJson(Json json) => ProviderCard(
    slug: json['slug'] as String,
    displayName: json['display_name'] as String,
    headline: json['headline'] as String? ?? '',
    categories: _list(json['categories'], Category.fromJson),
    city: Place.fromJson(json['city'] as Json),
    ratingAvg: (json['rating_avg'] as num).toDouble(),
    ratingCount: json['rating_count'] as int,
    completedJobs: json['completed_jobs'] as int,
    yearsExperience: json['years_experience'] as int,
    isVerified: json['is_verified'] as bool,
    acceptsConsultations: json['accepts_consultations'] as bool,
    consultationPrice: json['consultation_price'] as int,
    avatarUrl: json['avatar_url'] as String?,
    startingPrice: json['starting_price'] as int?,
  );

  final String slug;
  final String displayName;
  final String headline;
  final List<Category> categories;
  final Place city;
  final double ratingAvg;
  final int ratingCount;
  final int completedJobs;
  final int yearsExperience;
  final bool isVerified;
  final bool acceptsConsultations;
  final int consultationPrice;
  final String? avatarUrl;
  final int? startingPrice;
}

class ProviderDetail extends ProviderCard {
  const ProviderDetail({
    required super.slug,
    required super.displayName,
    required super.headline,
    required super.categories,
    required super.city,
    required super.ratingAvg,
    required super.ratingCount,
    required super.completedJobs,
    required super.yearsExperience,
    required super.isVerified,
    required super.acceptsConsultations,
    required super.consultationPrice,
    super.avatarUrl,
    super.startingPrice,
    required this.bio,
    required this.services,
    required this.availability,
    required this.districts,
    required this.languages,
    required this.portfolio,
    required this.memberSince,
    required this.consultationMode,
    required this.consultationDurationMinutes,
    this.status,
    this.allServices = const [],
    this.payoutAccountHolder = '',
    this.payoutRibLast4 = '',
  });

  factory ProviderDetail.fromJson(Json json) {
    final card = ProviderCard.fromJson(json);
    return ProviderDetail(
      slug: card.slug,
      displayName: card.displayName,
      headline: card.headline,
      categories: card.categories,
      city: card.city,
      ratingAvg: card.ratingAvg,
      ratingCount: card.ratingCount,
      completedJobs: card.completedJobs,
      yearsExperience: card.yearsExperience,
      isVerified: card.isVerified,
      acceptsConsultations: card.acceptsConsultations,
      consultationPrice: card.consultationPrice,
      avatarUrl: card.avatarUrl,
      startingPrice: card.startingPrice,
      bio: json['bio'] as String? ?? '',
      services: _list(json['services'], Service.fromJson),
      availability: _list(json['availability'], AvailabilityRule.fromJson),
      districts: _list(json['districts'], Place.fromJson),
      languages: _strings(json['languages']),
      portfolio: _list(json['portfolio'], Portfolio.fromJson),
      memberSince: _dateRequired(json['member_since']),
      consultationMode: json['consultation_mode'] as String? ?? 'on_site',
      consultationDurationMinutes: json['consultation_duration_minutes'] as int? ?? 30,
      status: json['status'] as String?,
      allServices: _list(json['all_services'], Service.fromJson),
      payoutAccountHolder: json['payout_account_holder'] as String? ?? '',
      payoutRibLast4: json['payout_rib_last4'] as String? ?? '',
    );
  }

  final String bio;
  final List<Service> services;
  final List<AvailabilityRule> availability;
  final List<Place> districts;
  final List<String> languages;
  final List<Portfolio> portfolio;
  final DateTime memberSince;
  final String consultationMode;
  final int consultationDurationMinutes;

  /// Only in the professional's own profile (`/pro/profile`).
  final String? status;
  final List<Service> allServices;
  final String payoutAccountHolder;
  final String payoutRibLast4;
}

class SlotDay {
  const SlotDay(this.date, this.slots);

  factory SlotDay.fromJson(Json json) =>
      SlotDay(json['date'] as String, (json['slots'] as List<dynamic>).map((s) => s as String).toList());

  /// "YYYY-MM-DD" in Moroccan time.
  final String date;

  /// ISO date-times with offset, sent back unchanged when booking.
  final List<String> slots;
}

class Review {
  const Review({
    required this.id,
    required this.rating,
    required this.comment,
    required this.customerName,
    required this.createdAt,
    required this.providerReply,
    this.title = '',
    this.providerName = '',
    this.providerSlug = '',
    this.bookingReference = '',
    this.isPublished = true,
  });

  factory Review.fromJson(Json json) => Review(
    id: json['id'] as int,
    rating: json['rating'] as int,
    comment: json['comment'] as String? ?? '',
    customerName: json['customer_name'] as String? ?? '',
    createdAt: _dateRequired(json['created_at']),
    providerReply: json['provider_reply'] as String? ?? '',
    title: (json['service_title'] ?? json['booking_title'] ?? '') as String,
    providerName: json['provider_name'] as String? ?? '',
    providerSlug: json['provider_slug'] as String? ?? '',
    bookingReference: json['booking_reference'] as String? ?? '',
    isPublished: json['is_published'] as bool? ?? true,
  );

  final int id;
  final int rating;
  final String comment;
  final String customerName;
  final DateTime createdAt;
  final String providerReply;
  final String title;
  final String providerName;
  final String providerSlug;
  final String bookingReference;
  final bool isPublished;
}

class Fees {
  const Fees({this.baseAmount, this.customerFee, this.totalAmount, this.freeCancellationHours});

  factory Fees.fromJson(Json json) => Fees(
    baseAmount: json['base_amount'] as int?,
    customerFee: json['customer_fee'] as int?,
    totalAmount: json['total_amount'] as int?,
    freeCancellationHours: json['free_cancellation_hours'] as int?,
  );

  final int? baseAmount;
  final int? customerFee;
  final int? totalAmount;
  final int? freeCancellationHours;
}

class Estimate {
  const Estimate({required this.title, required this.fees, required this.onQuote, required this.durationMinutes});

  factory Estimate.fromJson(Json json) => Estimate(
    title: json['title'] as String,
    fees: Fees.fromJson(json['fees'] as Json),
    onQuote: json['on_quote'] as bool,
    durationMinutes: json['duration_minutes'] as int,
  );

  final String title;
  final Fees fees;
  final bool onQuote;
  final int durationMinutes;
}

class Party {
  const Party({required this.name, this.avatarUrl, this.phone, this.slug});

  factory Party.fromJson(Json json) => Party(
    name: json['name'] as String,
    avatarUrl: json['avatar_url'] as String?,
    phone: json['phone'] as String?,
    slug: json['slug'] as String?,
  );

  final String name;
  final String? avatarUrl;
  final String? phone;
  final String? slug;
}

class BookingSummary {
  const BookingSummary({
    required this.reference,
    required this.kind,
    required this.status,
    required this.title,
    required this.category,
    required this.counterpart,
    required this.district,
    required this.scheduledStart,
    required this.scheduledEnd,
    this.totalAmount,
    this.expiresAt,
  });

  factory BookingSummary.fromJson(Json json) => BookingSummary(
    reference: json['reference'] as String,
    kind: json['kind'] as String,
    status: json['status'] as String,
    title: json['title'] as String,
    category: Category.fromJson(json['category'] as Json),
    counterpart: Party.fromJson(json['counterpart'] as Json),
    district: Place.fromJson(json['district'] as Json),
    scheduledStart: _dateRequired(json['scheduled_start']),
    scheduledEnd: _dateRequired(json['scheduled_end']),
    totalAmount: json['total_amount'] as int?,
    expiresAt: _date(json['expires_at']),
  );

  final String reference;
  final String kind;
  final String status;
  final String title;
  final Category category;
  final Party counterpart;
  final Place district;
  final DateTime scheduledStart;
  final DateTime scheduledEnd;
  final int? totalAmount;
  final DateTime? expiresAt;
}

class Quote {
  const Quote({
    required this.id,
    required this.title,
    required this.description,
    required this.amount,
    required this.status,
    required this.validUntil,
    required this.durationMinutes,
    required this.fees,
    this.bookingReference,
  });

  factory Quote.fromJson(Json json) => Quote(
    id: json['id'] as int,
    title: json['title'] as String,
    description: json['description'] as String? ?? '',
    amount: json['amount'] as int,
    status: json['status'] as String,
    validUntil: _dateRequired(json['valid_until']),
    durationMinutes: json['estimated_duration_minutes'] as int,
    fees: Fees.fromJson(json['fees'] as Json),
    bookingReference: json['booking_reference'] as String?,
  );

  final int id;
  final String title;
  final String description;
  final int amount;
  final String status;
  final DateTime validUntil;
  final int durationMinutes;
  final Fees fees;
  final String? bookingReference;
}

class BookingEvent {
  const BookingEvent({required this.toStatus, required this.note, required this.createdAt});

  factory BookingEvent.fromJson(Json json) => BookingEvent(
    toStatus: json['to_status'] as String,
    note: json['note'] as String? ?? '',
    createdAt: _dateRequired(json['created_at']),
  );

  final String toStatus;
  final String note;
  final DateTime createdAt;
}

class BookingDetail extends BookingSummary {
  const BookingDetail({
    required super.reference,
    required super.kind,
    required super.status,
    required super.title,
    required super.category,
    required super.counterpart,
    required super.district,
    required super.scheduledStart,
    required super.scheduledEnd,
    super.totalAmount,
    super.expiresAt,
    required this.viewerRole,
    required this.actions,
    required this.description,
    required this.providerNote,
    required this.fees,
    required this.quotes,
    required this.events,
    required this.quantity,
    required this.pricingUnit,
    required this.consultationMode,
    this.addressLine,
    this.addressDetails,
    this.conversationId,
    this.disputeId,
    this.reviewId,
    this.paymentStatus,
    this.cancellationReason = '',
    this.providerNet,
    this.providerCommission,
  });

  factory BookingDetail.fromJson(Json json) {
    final summary = BookingSummary.fromJson(json);
    final earning = json['provider_earning'] as Json?;
    return BookingDetail(
      reference: summary.reference,
      kind: summary.kind,
      status: summary.status,
      title: summary.title,
      category: summary.category,
      counterpart: summary.counterpart,
      district: summary.district,
      scheduledStart: summary.scheduledStart,
      scheduledEnd: summary.scheduledEnd,
      totalAmount: summary.totalAmount,
      expiresAt: summary.expiresAt,
      viewerRole: json['viewer_role'] as String,
      actions: _strings(json['actions']).toSet(),
      description: json['description'] as String? ?? '',
      providerNote: json['provider_note'] as String? ?? '',
      fees: Fees.fromJson(json['fees'] as Json),
      quotes: _list(json['quotes'], Quote.fromJson),
      events: _list(json['events'], BookingEvent.fromJson),
      quantity: json['quantity'] as int? ?? 1,
      pricingUnit: json['pricing_unit'] as String? ?? 'fixed',
      consultationMode: json['consultation_mode'] as String? ?? '',
      addressLine: json['address_line'] as String?,
      addressDetails: json['address_details'] as String?,
      conversationId: json['conversation_id'] as int?,
      disputeId: json['dispute_id'] as int?,
      reviewId: json['review_id'] as int?,
      paymentStatus: json['payment_status'] as String?,
      cancellationReason: json['cancellation_reason'] as String? ?? '',
      providerNet: earning?['net'] as int?,
      providerCommission: earning?['commission'] as int?,
    );
  }

  /// `customer`, `provider` or `staff`.
  final String viewerRole;

  /// What the viewer may do now: `pay`, `cancel`, `accept`, `send_quote`...
  final Set<String> actions;
  final String description;
  final String providerNote;
  final Fees fees;
  final List<Quote> quotes;
  final List<BookingEvent> events;
  final int quantity;
  final String pricingUnit;
  final String consultationMode;
  final String? addressLine;
  final String? addressDetails;
  final int? conversationId;
  final int? disputeId;
  final int? reviewId;
  final String? paymentStatus;
  final String cancellationReason;
  final int? providerNet;
  final int? providerCommission;

  bool can(String action) => actions.contains(action);
}

class Checkout {
  const Checkout({required this.checkoutUrl, required this.paymentReference, required this.totalAmount});

  factory Checkout.fromJson(Json json) => Checkout(
    checkoutUrl: json['checkout_url'] as String,
    paymentReference: json['payment_reference'] as String,
    totalAmount: json['total_amount'] as int,
  );

  final String checkoutUrl;
  final String paymentReference;
  final int totalAmount;
}

class Conversation {
  const Conversation({
    required this.id,
    required this.counterpartName,
    required this.unreadCount,
    required this.providerSlug,
    required this.asProvider,
    this.counterpartAvatarUrl,
    this.lastMessage,
    this.lastMessageAt,
  });

  factory Conversation.fromJson(Json json) => Conversation(
    id: json['id'] as int,
    counterpartName: json['counterpart_name'] as String,
    unreadCount: json['unread_count'] as int,
    providerSlug: json['provider_slug'] as String,
    asProvider: json['viewer_role'] == 'provider',
    counterpartAvatarUrl: json['counterpart_avatar_url'] as String?,
    lastMessage: json['last_message'] as String?,
    lastMessageAt: _date(json['last_message_at']),
  );

  final int id;
  final String counterpartName;
  final int unreadCount;
  final String providerSlug;

  /// Whether the user is the professional in this conversation.
  final bool asProvider;
  final String? counterpartAvatarUrl;
  final String? lastMessage;
  final DateTime? lastMessageAt;
}

class Message {
  const Message({required this.id, required this.body, required this.mine, required this.createdAt});

  factory Message.fromJson(Json json) => Message(
    id: json['id'] as int,
    body: json['body'] as String,
    mine: json['mine'] as bool,
    createdAt: _dateRequired(json['created_at']),
  );

  final int id;
  final String body;
  final bool mine;
  final DateTime createdAt;
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.data,
    required this.createdAt,
    this.readAt,
  });

  factory AppNotification.fromJson(Json json) => AppNotification(
    id: json['id'] as int,
    kind: json['kind'] as String,
    title: json['title'] as String,
    body: json['body'] as String? ?? '',
    data: (json['data'] as Json?) ?? const {},
    createdAt: _dateRequired(json['created_at']),
    readAt: _date(json['read_at']),
  );

  final int id;
  final String kind;
  final String title;
  final String body;
  final Json data;
  final DateTime createdAt;
  final DateTime? readAt;

  bool get unread => readAt == null;

  /// The booking this notification is about, if any.
  String? get bookingReference => data['booking'] as String? ?? data['reference'] as String?;
}

class DisputeMessage {
  const DisputeMessage({
    required this.id,
    required this.authorName,
    required this.body,
    required this.mine,
    required this.fromStaff,
    required this.createdAt,
  });

  factory DisputeMessage.fromJson(Json json) => DisputeMessage(
    id: json['id'] as int,
    authorName: json['author_name'] as String,
    body: json['body'] as String,
    mine: json['mine'] as bool,
    fromStaff: json['from_staff'] as bool,
    createdAt: _dateRequired(json['created_at']),
  );

  final int id;
  final String authorName;
  final String body;
  final bool mine;
  final bool fromStaff;
  final DateTime createdAt;
}

class Dispute {
  const Dispute({
    required this.id,
    required this.bookingReference,
    required this.bookingTitle,
    required this.reason,
    required this.description,
    required this.status,
    required this.resolution,
    required this.resolutionNote,
    required this.refundAmount,
    required this.messages,
    required this.createdAt,
  });

  factory Dispute.fromJson(Json json) => Dispute(
    id: json['id'] as int,
    bookingReference: json['booking_reference'] as String,
    bookingTitle: json['booking_title'] as String,
    reason: json['reason'] as String,
    description: json['description'] as String,
    status: json['status'] as String,
    resolution: json['resolution'] as String? ?? '',
    resolutionNote: json['resolution_note'] as String? ?? '',
    refundAmount: json['refund_amount'] as int? ?? 0,
    messages: _list(json['messages'], DisputeMessage.fromJson),
    createdAt: _dateRequired(json['created_at']),
  );

  final int id;
  final String bookingReference;
  final String bookingTitle;
  final String reason;
  final String description;
  final String status;
  final String resolution;
  final String resolutionNote;
  final int refundAmount;
  final List<DisputeMessage> messages;
  final DateTime createdAt;
}

class Dashboard {
  const Dashboard({
    required this.status,
    required this.pendingRequests,
    required this.awaitingPayment,
    required this.upcoming,
    required this.completed,
    required this.openDisputes,
    required this.ratingAvg,
    required this.ratingCount,
    required this.available,
    required this.checklist,
  });

  factory Dashboard.fromJson(Json json) => Dashboard(
    status: json['status'] as String,
    pendingRequests: json['pending_requests'] as int,
    awaitingPayment: json['awaiting_payment'] as int,
    upcoming: json['upcoming'] as int,
    completed: json['completed'] as int,
    openDisputes: json['open_disputes'] as int,
    ratingAvg: (json['rating_avg'] as num).toDouble(),
    ratingCount: json['rating_count'] as int,
    available: (json['earnings'] as Json)['available'] as int,
    checklist: {for (final e in ((json['profile_checklist'] as Json?) ?? const {}).entries) e.key: e.value == true},
  );

  final String status;
  final int pendingRequests;
  final int awaitingPayment;
  final int upcoming;
  final int completed;
  final int openDisputes;
  final double ratingAvg;
  final int ratingCount;

  /// Money ready to be paid out, in centimes.
  final int available;

  /// Item -> done (`bio`, `avatar`, `services`, `availability`, `portfolio`, `payout_account`).
  final Map<String, bool> checklist;
}

class EarningsSummary {
  const EarningsSummary({
    required this.held,
    required this.available,
    required this.payoutPending,
    required this.paidOut,
    required this.payoutAccountReady,
  });

  factory EarningsSummary.fromJson(Json json) => EarningsSummary(
    held: json['held'] as int,
    available: json['available'] as int,
    payoutPending: json['payout_pending'] as int,
    paidOut: json['paid_out'] as int,
    payoutAccountReady: json['payout_account_ready'] as bool,
  );

  final int held;
  final int available;
  final int payoutPending;
  final int paidOut;
  final bool payoutAccountReady;
}

class Earning {
  const Earning({
    required this.bookingReference,
    required this.bookingTitle,
    required this.grossAmount,
    required this.commission,
    required this.amount,
    required this.status,
    required this.createdAt,
  });

  factory Earning.fromJson(Json json) => Earning(
    bookingReference: json['booking_reference'] as String,
    bookingTitle: json['booking_title'] as String,
    grossAmount: json['gross_amount'] as int,
    commission: json['commission'] as int,
    amount: json['amount'] as int,
    status: json['status'] as String,
    createdAt: _dateRequired(json['created_at']),
  );

  final String bookingReference;
  final String bookingTitle;
  final int grossAmount;
  final int commission;
  final int amount;
  final String status;
  final DateTime createdAt;
}

class Payout {
  const Payout({required this.reference, required this.amount, required this.status, required this.createdAt});

  factory Payout.fromJson(Json json) => Payout(
    reference: json['reference'] as String,
    amount: json['amount'] as int,
    status: json['status'] as String,
    createdAt: _dateRequired(json['created_at']),
  );

  final String reference;
  final int amount;
  final String status;
  final DateTime createdAt;
}

class TimeOff {
  const TimeOff({required this.id, required this.startsAt, required this.endsAt, required this.reason});

  factory TimeOff.fromJson(Json json) => TimeOff(
    id: json['id'] as int,
    startsAt: _dateRequired(json['starts_at']),
    endsAt: _dateRequired(json['ends_at']),
    reason: json['reason'] as String? ?? '',
  );

  final int id;
  final DateTime startsAt;
  final DateTime endsAt;
  final String reason;
}
