import 'package:flutter/widgets.dart';

import '../api/client.dart';
import '../l10n/app_localizations.dart';

export '../l10n/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l => AppLocalizations.of(this);

  /// Current language code (`fr`, `ar`, `en` or `es`), for number and date formatting.
  String get lang => Localizations.localeOf(this).languageCode;
}

/// A user-facing message for an error thrown by the API client.
String errorMessage(AppLocalizations l, Object error) {
  if (error is! ApiException) return l.errorsGeneric;
  return switch (error.code) {
    'network_error' => l.errorsNetwork,
    'not_found' => l.errorsNotFound,
    'forbidden' => l.errorsForbidden,
    'not_authenticated' => l.errorsNotAuthenticated,
    'validation_error' => l.errorsValidationError,
    'invalid_credentials' => l.errorsInvalidCredentials,
    'account_suspended' => l.errorsAccountSuspended,
    'email_taken' => l.errorsEmailTaken,
    'weak_password' => l.errorsWeakPassword,
    'slot_unavailable' => l.errorsSlotUnavailable,
    'district_not_served' => l.errorsDistrictNotServed,
    'provider_unavailable' => l.errorsProviderUnavailable,
    'cannot_book_yourself' => l.errorsCannotBookYourself,
    'amount_required' => l.errorsAmountRequired,
    'too_early' => l.errorsTooEarly,
    'invalid_state' => l.errorsInvalidState,
    'payout_below_minimum' => l.errorsPayoutBelowMinimum,
    'payout_account_missing' => l.errorsPayoutAccountMissing,
    'invalid_rib' => l.errorsInvalidRib,
    'consultation_price_too_high' => l.errorsConsultationPriceTooHigh,
    'dispute_window_closed' => l.errorsDisputeWindowClosed,
    'already_reviewed' => l.errorsAlreadyReviewed,
    'invalid_image' => l.errorsInvalidImage,
    'image_too_large' => l.errorsImageTooLarge,
    'too_many_requests' => l.errorsTooManyRequests,
    'invalid_availability' => l.errorsInvalidAvailability,
    'category_not_in_profile' => l.errorsCategoryNotInProfile,
    'unknown_city' => l.errorsUnknownCity,
    'unknown_district' => l.errorsUnknownDistrict,
    _ => error.detail.isNotEmpty && error.status < 500 ? error.detail : l.errorsGeneric,
  };
}

/// Localised label of a booking status.
String statusLabel(AppLocalizations l, String status) => switch (status) {
  'pending' => l.statusPending,
  'awaiting_payment' => l.statusAwaitingPayment,
  'confirmed' => l.statusConfirmed,
  'in_progress' => l.statusInProgress,
  'completed' => l.statusCompleted,
  'disputed' => l.statusDisputed,
  'cancelled' => l.statusCancelled,
  'declined' => l.statusDeclined,
  'expired' => l.statusExpired,
  'refunded' => l.statusRefunded,
  _ => status,
};

String unitLabel(AppLocalizations l, String unit) => switch (unit) {
  'fixed' => l.unitsFixed,
  'hourly' => l.unitsHourly,
  'per_sqm' => l.unitsPerSqm,
  'on_quote' => l.unitsOnQuote,
  _ => unit,
};

String weekdayLabel(AppLocalizations l, int weekday) =>
    [l.weekdays0, l.weekdays1, l.weekdays2, l.weekdays3, l.weekdays4, l.weekdays5, l.weekdays6][weekday];

String disputeReasonLabel(AppLocalizations l, String reason) => switch (reason) {
  'no_show' => l.disputeReasonsNoShow,
  'poor_quality' => l.disputeReasonsPoorQuality,
  'incomplete' => l.disputeReasonsIncomplete,
  'damage' => l.disputeReasonsDamage,
  'overcharge' => l.disputeReasonsOvercharge,
  'customer_issue' => l.disputeReasonsCustomerIssue,
  _ => l.disputeReasonsOther,
};

String disputeStatusLabel(AppLocalizations l, String status) => switch (status) {
  'open' => l.disputesOpen,
  'under_review' => l.disputesUnderReview,
  'resolved' => l.disputesResolved,
  _ => status,
};

String resolutionLabel(AppLocalizations l, String resolution) => switch (resolution) {
  'full_refund' => l.disputesFullRefund,
  'partial_refund' => l.disputesPartialRefund,
  'release' => l.disputesRelease,
  _ => resolution,
};

String languageName(AppLocalizations l, String code) => switch (code) {
  'ar' => l.languageNamesAr,
  'fr' => l.languageNamesFr,
  'es' => l.languageNamesEs,
  'en' => l.languageNamesEn,
  'zgh' => l.languageNamesZgh,
  _ => code,
};

String earningStatusLabel(AppLocalizations l, String status) => switch (status) {
  'held' => l.earningStatusHeld,
  'available' => l.earningStatusAvailable,
  'paid_out' => l.earningStatusPaidOut,
  'reversed' => l.earningStatusReversed,
  _ => status,
};

String payoutStatusLabel(AppLocalizations l, String status) => switch (status) {
  'requested' => l.payoutStatusRequested,
  'paid' => l.payoutStatusPaid,
  'rejected' => l.payoutStatusRejected,
  _ => status,
};

String providerStatusMessage(AppLocalizations l, String status) => switch (status) {
  'approved' => l.proStatusApproved,
  'suspended' => l.proStatusSuspended,
  'rejected' => l.proStatusRejected,
  _ => l.proStatusPending,
};
