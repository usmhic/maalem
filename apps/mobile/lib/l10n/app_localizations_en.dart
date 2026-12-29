// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navSearch => 'Find a pro';

  @override
  String get navBookings => 'Bookings';

  @override
  String get navMessages => 'Messages';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navAccount => 'My account';

  @override
  String get navPro => 'Pro area';

  @override
  String get navStaff => 'Back office';

  @override
  String get navLogin => 'Log in';

  @override
  String get navRegister => 'Sign up';

  @override
  String get navLogout => 'Log out';

  @override
  String get navLanguage => 'Language';

  @override
  String get navMenu => 'Menu';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonBack => 'Back';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonSend => 'Send';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonSeeAll => 'See all';

  @override
  String get commonFrom => 'From';

  @override
  String get commonFree => 'Free';

  @override
  String get commonVerified => 'Verified';

  @override
  String commonReviews(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n reviews', one: '$n review');
    return '$_temp0';
  }

  @override
  String commonJobs(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n jobs', one: '$n job');
    return '$_temp0';
  }

  @override
  String commonYears(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n years of experience',
      one: '$n year of experience',
    );
    return '$_temp0';
  }

  @override
  String commonMinutes(int n) {
    return '$n min';
  }

  @override
  String get commonOptional => 'optional';

  @override
  String get commonSaved => 'Saved.';

  @override
  String get commonNone => 'None';

  @override
  String get commonTotal => 'Total';

  @override
  String get commonStatus => 'Status';

  @override
  String get commonDate => 'Date';

  @override
  String get commonPrevious => 'Previous';

  @override
  String get commonNext => 'Next';

  @override
  String commonPage(int n) {
    return 'Page $n';
  }

  @override
  String get unitsFixed => 'fixed price';

  @override
  String get unitsHourly => '/ hour';

  @override
  String get unitsPerSqm => '/ m²';

  @override
  String get unitsOnQuote => 'on quote';

  @override
  String get statusPending => 'Waiting for the pro';

  @override
  String get statusAwaitingPayment => 'To pay';

  @override
  String get statusConfirmed => 'Confirmed';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusDisputed => 'In dispute';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusDeclined => 'Declined';

  @override
  String get statusExpired => 'Expired';

  @override
  String get statusRefunded => 'Refunded';

  @override
  String get kindService => 'Service visit';

  @override
  String get kindConsultation => 'Consultation';

  @override
  String get homeTitle => 'Trusted pros, close to you';

  @override
  String get homeSubtitle =>
      'Plumbers, electricians, painters, technicians… across Morocco. Compare, book and pay with peace of mind.';

  @override
  String get homeSearchPlaceholder => 'E.g. water leak, air conditioner, painting…';

  @override
  String get homeSearchButton => 'Search';

  @override
  String get homeCities => 'Maalem in your city';

  @override
  String get homeCategories => 'Popular services';

  @override
  String get homeTopPros => 'Recommended pros';

  @override
  String get homeHow => 'How it works';

  @override
  String get homeStep1 => 'Describe what you need';

  @override
  String get homeStep1Text => 'Pick a service, or ask for a low-cost consultation to get a diagnosis.';

  @override
  String get homeStep2 => 'Choose a pro';

  @override
  String get homeStep2Text => 'Compare reviews, prices and availability of professionals in your neighbourhood.';

  @override
  String get homeStep3 => 'Pay securely';

  @override
  String get homeStep3Text => 'You see the total price before paying. The pro is paid once the job is done.';

  @override
  String get homeBecomePro => 'Are you a tradesperson or technician?';

  @override
  String get homeBecomeProText =>
      'Create your profile for free, set your prices and get requests from customers in your city.';

  @override
  String get homeBecomeProCta => 'Become a pro on Maalem';

  @override
  String get searchTitle => 'Find a professional';

  @override
  String get searchCategory => 'Service';

  @override
  String get searchCity => 'City';

  @override
  String get searchAllCities => 'All of Morocco';

  @override
  String get searchAllCategories => 'All services';

  @override
  String get searchDistrict => 'Neighbourhood';

  @override
  String get searchAllDistricts => 'Whole city';

  @override
  String get searchKeywords => 'Keywords';

  @override
  String get searchSort => 'Sort by';

  @override
  String get searchSortRecommended => 'Recommended';

  @override
  String get searchSortRating => 'Top rated';

  @override
  String get searchSortPrice => 'Lowest price';

  @override
  String get searchSortReviews => 'Most reviews';

  @override
  String get searchSortNewest => 'Newest';

  @override
  String get searchMinRating => 'Minimum rating';

  @override
  String get searchMaxPrice => 'Max price (MAD)';

  @override
  String get searchAvailableOn => 'Available on';

  @override
  String get searchConsultations => 'Offers consultations';

  @override
  String get searchVerified => 'Verified identity';

  @override
  String get searchApply => 'Filter';

  @override
  String searchResults(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n professionals', one: '$n professional');
    return '$_temp0';
  }

  @override
  String get searchEmpty => 'No professional matches these filters yet.';

  @override
  String get providerAbout => 'About';

  @override
  String get providerServices => 'Services and prices';

  @override
  String get providerPortfolio => 'Past work';

  @override
  String get providerReviews => 'Customer reviews';

  @override
  String get providerHours => 'Opening hours';

  @override
  String get providerDistricts => 'Areas served';

  @override
  String get providerWholeCity => 'Whole city';

  @override
  String get providerBook => 'Book';

  @override
  String get providerConsult => 'Ask for a consultation';

  @override
  String providerConsultationPrice(String price) {
    return 'Consultation: $price';
  }

  @override
  String get providerConsultationHint => 'The pro assesses your problem and sends you a quote before any work.';

  @override
  String get providerMessage => 'Send a message';

  @override
  String get providerMessagePlaceholder => 'Hello, I’d like to know if…';

  @override
  String providerMemberSince(String date) {
    return 'Member since $date';
  }

  @override
  String get providerLanguages => 'Languages';

  @override
  String get providerNoReviews => 'No reviews yet.';

  @override
  String get providerReplyFrom => 'Reply from the pro';

  @override
  String get providerClosed => 'Closed';

  @override
  String bookTitle(String name) {
    return 'Book $name';
  }

  @override
  String bookConsultationTitle(String name) {
    return 'Consultation with $name';
  }

  @override
  String get bookService => 'Service';

  @override
  String get bookCategory => 'Field';

  @override
  String get bookQuantityHours => 'Number of hours';

  @override
  String get bookQuantitySqm => 'Area (m²)';

  @override
  String get bookSlot => 'Choose a time';

  @override
  String get bookNoSlots => 'No free times on these days.';

  @override
  String get bookEarlier => 'Earlier days';

  @override
  String get bookLater => 'Later days';

  @override
  String get bookDistrict => 'Neighbourhood';

  @override
  String get bookAddress => 'Address';

  @override
  String get bookAddressDetails => 'More details (floor, landmark…)';

  @override
  String get bookAddressPrivacy => 'Your exact address is only shared with the pro once they accept.';

  @override
  String get bookDescription => 'Describe the problem';

  @override
  String get bookDescriptionHint => 'The more precise your description, the faster the pro can answer.';

  @override
  String get bookMode => 'Type of consultation';

  @override
  String get bookOnSite => 'On site';

  @override
  String get bookRemote => 'By phone / video';

  @override
  String get bookSummary => 'Summary';

  @override
  String get bookPrice => 'Professional’s price';

  @override
  String get bookFee => 'Service fee';

  @override
  String get bookOnQuote => 'Price on quote';

  @override
  String get bookOnQuoteHint => 'The pro will suggest a price when accepting your request. You only pay if you agree.';

  @override
  String bookFreeCancellation(int h) {
    return 'Free cancellation up to $h h before the appointment.';
  }

  @override
  String get bookPayLater => 'You only pay once the pro accepts.';

  @override
  String get bookSubmit => 'Send the request';

  @override
  String get bookLoginRequired => 'Log in to book.';

  @override
  String get bookPickSlot => 'Choose a time.';

  @override
  String get bookingsTitle => 'My bookings';

  @override
  String get bookingsActive => 'Current';

  @override
  String get bookingsPast => 'History';

  @override
  String get bookingsEmpty => 'No bookings yet.';

  @override
  String bookingsWith(String name) {
    return 'with $name';
  }

  @override
  String get bookingsReference => 'Reference';

  @override
  String get bookingsWhen => 'Appointment';

  @override
  String get bookingsWhere => 'Address';

  @override
  String get bookingsDescription => 'Your request';

  @override
  String get bookingsProviderNote => 'Message from the pro';

  @override
  String get bookingsContact => 'Contact';

  @override
  String bookingsPay(String amount) {
    return 'Pay $amount';
  }

  @override
  String bookingsExpiresAt(String date) {
    return 'To do before $date';
  }

  @override
  String get bookingsCancel => 'Cancel the booking';

  @override
  String get bookingsCancelReason => 'Reason (optional)';

  @override
  String get bookingsCancelWarning => 'Depending on the cancellation terms, fees may apply.';

  @override
  String get bookingsReview => 'Leave a review';

  @override
  String get bookingsRating => 'Rating';

  @override
  String get bookingsComment => 'Comment';

  @override
  String get bookingsSendReview => 'Post the review';

  @override
  String get bookingsConfirmCompletion => 'Confirm the job is done';

  @override
  String get bookingsConfirmCompletionHint =>
      'The payment is then released to the professional. Without a confirmation or a dispute, it is released automatically once the claim period ends.';

  @override
  String get bookingsDispute => 'Report a problem';

  @override
  String get bookingsDisputeReason => 'Reason';

  @override
  String get bookingsDisputeDescription => 'Explain what happened';

  @override
  String get bookingsOpenDispute => 'Open a dispute';

  @override
  String get bookingsViewDispute => 'See the dispute';

  @override
  String get bookingsQuotes => 'Quotes';

  @override
  String bookingsQuoteFrom(String title) {
    return 'Quote: $title';
  }

  @override
  String bookingsValidUntil(String date) {
    return 'Valid until $date';
  }

  @override
  String get bookingsAcceptQuote => 'Accept and book';

  @override
  String get bookingsDeclineQuote => 'Decline';

  @override
  String get bookingsChooseDate => 'Preferred date and time';

  @override
  String get bookingsFollowUp => 'Job after the consultation';

  @override
  String bookingsFromConsultation(String ref) {
    return 'After consultation $ref';
  }

  @override
  String get bookingsHistory => 'History';

  @override
  String get bookingsPaymentSuccess => 'Payment received. Your booking is confirmed.';

  @override
  String get bookingsPaymentFailed => 'The payment didn’t go through. You can try again.';

  @override
  String get bookingsPaymentPending => 'Checking the payment…';

  @override
  String get bookingsMessage => 'Message the pro';

  @override
  String bookingsRefunded(String amount) {
    return 'Refunded: $amount';
  }

  @override
  String get disputeReasonsNoShow => 'The pro didn’t show up';

  @override
  String get disputeReasonsPoorQuality => 'Poor workmanship';

  @override
  String get disputeReasonsIncomplete => 'Unfinished work';

  @override
  String get disputeReasonsDamage => 'Damage caused';

  @override
  String get disputeReasonsOvercharge => 'Asked for extra payment';

  @override
  String get disputeReasonsCustomerIssue => 'Problem with the customer';

  @override
  String get disputeReasonsOther => 'Other';

  @override
  String disputesTitle(String ref) {
    return 'Dispute · $ref';
  }

  @override
  String get disputesOpen => 'Open';

  @override
  String get disputesUnderReview => 'Under review';

  @override
  String get disputesResolved => 'Resolved';

  @override
  String get disputesResolution => 'Decision';

  @override
  String get disputesFullRefund => 'Full refund';

  @override
  String get disputesPartialRefund => 'Partial refund';

  @override
  String get disputesRelease => 'Payment released to the professional';

  @override
  String get disputesTeam => 'Maalem team';

  @override
  String get disputesAddMessage => 'Add a message or more details';

  @override
  String get messagesTitle => 'Messages';

  @override
  String get messagesEmpty => 'No conversations.';

  @override
  String get messagesPlaceholder => 'Your message…';

  @override
  String get messagesYou => 'You';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEmpty => 'No notifications.';

  @override
  String get notificationsMarkAll => 'Mark all as read';

  @override
  String get accountTitle => 'My account';

  @override
  String get accountProfile => 'Profile';

  @override
  String get accountFullName => 'Full name';

  @override
  String get accountEmail => 'Email';

  @override
  String get accountPhone => 'Phone';

  @override
  String get accountLanguage => 'Language';

  @override
  String get accountPassword => 'Password';

  @override
  String get accountCurrentPassword => 'Current password';

  @override
  String get accountNewPassword => 'New password';

  @override
  String get accountChangePassword => 'Change password';

  @override
  String get accountPasswordChanged => 'Password changed. Log in again on your other devices.';

  @override
  String get accountPayments => 'My payments';

  @override
  String get accountReviews => 'My reviews';

  @override
  String get accountLogoutAll => 'Log out of all devices';

  @override
  String get accountDanger => 'Danger zone';

  @override
  String get accountDeleteAccount => 'Delete my account';

  @override
  String get accountDeleteHint => 'Your personal data will be anonymised. Bookings in progress must be finished first.';

  @override
  String get authLoginTitle => 'Log in';

  @override
  String get authRegisterTitle => 'Create an account';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Password';

  @override
  String get authPasswordHint => 'At least 8 characters; avoid common passwords.';

  @override
  String get authFullName => 'First and last name';

  @override
  String get authPhone => 'Phone (06…)';

  @override
  String get authLogin => 'Log in';

  @override
  String get authRegister => 'Create my account';

  @override
  String get authNoAccount => 'No account yet?';

  @override
  String get authHaveAccount => 'Already signed up?';

  @override
  String get authTerms => 'By creating an account, you accept Maalem’s terms of use.';

  @override
  String get authForgot => 'Forgot your password?';

  @override
  String get authForgotTitle => 'Forgot your password';

  @override
  String get authForgotIntro => 'Enter your account’s email. We will send you a link to choose a new password.';

  @override
  String get authSendLink => 'Send the link';

  @override
  String authLinkSent(String email) {
    return 'If $email has an account, a link has just been sent to it.';
  }

  @override
  String get authLinkSentHint => 'It is valid for one hour. Nothing there? Check your spam folder.';

  @override
  String get authBackToLogin => 'Back to log in';

  @override
  String get proDashboard => 'Dashboard';

  @override
  String get proBookings => 'Requests';

  @override
  String get proServices => 'Services';

  @override
  String get proAvailability => 'Availability';

  @override
  String get proProfile => 'Pro profile';

  @override
  String get proEarnings => 'Earnings';

  @override
  String get proReviews => 'Reviews';

  @override
  String get proOnboardingTitle => 'Become a professional on Maalem';

  @override
  String get proOnboardingIntro => 'Tell us the essentials. You complete the rest later, at your own pace.';

  @override
  String get proDisplayName => 'Display name (you or your business)';

  @override
  String get proCity => 'Your city';

  @override
  String get proHeadline => 'Headline';

  @override
  String get proBio => 'About you';

  @override
  String get proCategories => 'Your trades';

  @override
  String get proDistricts => 'Neighbourhoods served';

  @override
  String get proDistrictsHint => 'Leave everything unticked if you work across the whole city.';

  @override
  String get proYears => 'Years of experience';

  @override
  String get proLanguages => 'Languages spoken';

  @override
  String get proAcceptsConsultations => 'I offer consultations (diagnosis / quote)';

  @override
  String get proConsultationPrice => 'Consultation price (MAD, 0 = free)';

  @override
  String get proConsultationMode => 'Consultation type';

  @override
  String get proConsultationDuration => 'Consultation length (minutes)';

  @override
  String get proBoth => 'On site or remote';

  @override
  String get proCreate => 'Create my profile';

  @override
  String get proStatusPending =>
      'The Maalem team is reviewing your profile. Set up your services and hours in the meantime.';

  @override
  String get proStatusApproved => 'Your profile is live.';

  @override
  String get proStatusSuspended => 'Your profile is suspended. Please contact support.';

  @override
  String get proStatusRejected =>
      'Your profile was not approved. Correct what the team’s message says, then send it again.';

  @override
  String get proPendingRequests => 'New requests';

  @override
  String get proAwaitingPayment => 'Awaiting payment';

  @override
  String get proUpcoming => 'Upcoming';

  @override
  String get proCompleted => 'Completed';

  @override
  String get proOpenDisputes => 'Disputes';

  @override
  String get proChecklist => 'Complete your profile';

  @override
  String get proCheckBio => 'Add an introduction';

  @override
  String get proCheckAvatar => 'Add a photo';

  @override
  String get proCheckServices => 'Add at least one service';

  @override
  String get proCheckAvailability => 'Set your hours';

  @override
  String get proCheckPortfolio => 'Show your past work';

  @override
  String get proCheckPayoutAccount => 'Add your RIB to get paid';

  @override
  String get proHeld => 'Held (jobs in progress)';

  @override
  String get proAvailable => 'Available';

  @override
  String get proPayoutPending => 'Transfer requested';

  @override
  String get proPaidOut => 'Paid out';

  @override
  String get proRequestPayout => 'Request a transfer';

  @override
  String proPayoutMin(String amount) {
    return 'Minimum amount: $amount';
  }

  @override
  String get proPayouts => 'Transfers';

  @override
  String get proEarningsList => 'By booking';

  @override
  String get proCommission => 'Commission';

  @override
  String get proNet => 'Net for you';

  @override
  String get proPayoutAccount => 'Bank account';

  @override
  String get proAccountHolder => 'Account holder';

  @override
  String get proRib => 'RIB (24 digits)';

  @override
  String proRibSaved(String last4) {
    return 'Saved RIB ending in $last4';
  }

  @override
  String get proAddService => 'Add a service';

  @override
  String get proServiceTitle => 'Title';

  @override
  String get proServiceDescription => 'Description';

  @override
  String get proPricingUnit => 'Pricing';

  @override
  String get proPrice => 'Price (MAD)';

  @override
  String get proDuration => 'Estimated duration (minutes)';

  @override
  String get proActive => 'Visible';

  @override
  String get proHidden => 'Hidden';

  @override
  String get proWeeklyHours => 'Weekly hours';

  @override
  String get proHoursHint => 'Set the hours you work. Customers can only book within them.';

  @override
  String get proAddPeriod => 'Add a period';

  @override
  String get proTimeOff => 'Time off';

  @override
  String get proAddTimeOff => 'Block a period';

  @override
  String get proStart => 'Start';

  @override
  String get proEnd => 'End';

  @override
  String get proReason => 'Reason';

  @override
  String get proAvatar => 'Profile photo';

  @override
  String get proPortfolio => 'Past work';

  @override
  String get proAddPhoto => 'Add a photo';

  @override
  String get proCaption => 'Caption';

  @override
  String get proAccept => 'Accept';

  @override
  String get proAcceptPrice => 'Your price (MAD)';

  @override
  String get proAcceptNote => 'Message to the customer (optional)';

  @override
  String get proDecline => 'Decline';

  @override
  String get proDeclineReason => 'Reason for declining';

  @override
  String get proStartJob => 'Start the job';

  @override
  String get proCompleteJob => 'Mark as done';

  @override
  String get proCompleteNote => 'Report (optional)';

  @override
  String get proSendQuote => 'Send a quote';

  @override
  String get proQuoteTitle => 'Proposed work';

  @override
  String get proQuoteAmount => 'Amount (MAD)';

  @override
  String get proQuoteDuration => 'Estimated duration (minutes)';

  @override
  String get proQuoteValidity => 'Valid for (days)';

  @override
  String get proCustomer => 'Customer';

  @override
  String get proAddressHidden => 'Address visible once you accept';

  @override
  String get proReply => 'Reply';

  @override
  String get proReplyPlaceholder => 'Your public reply…';

  @override
  String get languageNamesAr => 'Arabic / Darija';

  @override
  String get languageNamesFr => 'French';

  @override
  String get languageNamesEs => 'Spanish';

  @override
  String get languageNamesEn => 'English';

  @override
  String get languageNamesZgh => 'Amazigh';

  @override
  String get earningStatusHeld => 'Held';

  @override
  String get earningStatusAvailable => 'Available';

  @override
  String get earningStatusPaidOut => 'Paid out';

  @override
  String get earningStatusReversed => 'Cancelled (refunded)';

  @override
  String get payoutStatusRequested => 'Requested';

  @override
  String get payoutStatusPaid => 'Paid';

  @override
  String get payoutStatusRejected => 'Rejected';

  @override
  String get providerStatusPending => 'To review';

  @override
  String get providerStatusApproved => 'Live';

  @override
  String get providerStatusSuspended => 'Suspended';

  @override
  String get providerStatusRejected => 'Rejected';

  @override
  String get proAreaViewPublic => 'See my public profile';

  @override
  String get proAreaRating => 'Average rating';

  @override
  String get proAreaNoServices => 'No services yet.';

  @override
  String get proAreaNoTimeOff => 'No time off planned.';

  @override
  String get proAreaNoReviews => 'No reviews yet.';

  @override
  String get proAreaNoEarnings => 'No earnings yet.';

  @override
  String get proAreaNoPayouts => 'No transfers.';

  @override
  String get proAreaPayoutRequested => 'Transfer requested. It will be processed within 2 working days.';

  @override
  String get proAreaPayoutAccountMissing => 'Add your RIB to your profile to receive transfers.';

  @override
  String get proAreaDay => 'Day';

  @override
  String get proAreaPeriods => 'Periods';

  @override
  String get proAreaClosedDay => 'Day off';

  @override
  String get proAreaSave => 'Save the hours';

  @override
  String get proAreaRemove => 'Remove';

  @override
  String get proAreaDeletePhoto => 'Delete the photo';

  @override
  String get proAreaChangeAvatar => 'Change the photo';

  @override
  String get proAreaUploadHint => 'JPEG, PNG or WebP, 5 MB maximum.';

  @override
  String get proAreaGross => 'Amount';

  @override
  String proAreaRepliedOn(String date) {
    return 'Reply posted on $date';
  }

  @override
  String get proAreaFilterPending => 'To handle';

  @override
  String get proAreaConsultation => 'Consultations';

  @override
  String get proAreaMinutesShort => 'min';

  @override
  String get weekdays0 => 'Monday';

  @override
  String get weekdays1 => 'Tuesday';

  @override
  String get weekdays2 => 'Wednesday';

  @override
  String get weekdays3 => 'Thursday';

  @override
  String get weekdays4 => 'Friday';

  @override
  String get weekdays5 => 'Saturday';

  @override
  String get weekdays6 => 'Sunday';

  @override
  String get errorsGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorsNotFound => 'Not found.';

  @override
  String get errorsForbidden => 'Access denied.';

  @override
  String get errorsNotAuthenticated => 'Log in to continue.';

  @override
  String get errorsValidationError => 'Some fields are invalid.';

  @override
  String get errorsInvalidCredentials => 'Incorrect email or password.';

  @override
  String get errorsEmailTaken => 'An account already exists with this email.';

  @override
  String get errorsWeakPassword => 'This password is too weak.';

  @override
  String get errorsSlotUnavailable => 'This time is no longer available. Please choose another one.';

  @override
  String get errorsDistrictNotServed => 'This professional doesn’t work in this neighbourhood.';

  @override
  String get errorsProviderUnavailable => 'This professional isn’t taking bookings at the moment.';

  @override
  String get errorsCannotBookYourself => 'You can’t book your own services.';

  @override
  String get errorsAmountRequired => 'Set a price to accept this request.';

  @override
  String get errorsTooEarly => 'It’s too early for this action.';

  @override
  String get errorsInvalidState => 'This action is no longer possible.';

  @override
  String get errorsPayoutBelowMinimum => 'The available amount is below the minimum transfer.';

  @override
  String get errorsPayoutAccountMissing => 'Add your RIB before requesting a transfer.';

  @override
  String get errorsInvalidRib => 'A Moroccan RIB has 24 digits.';

  @override
  String get errorsConsultationPriceTooHigh => 'The consultation price is too high for these trades.';

  @override
  String get errorsDisputeWindowClosed => 'The period for reporting a problem is over.';

  @override
  String get errorsAlreadyReviewed => 'You have already left a review.';

  @override
  String get errorsInvalidImage => 'Invalid image (JPEG, PNG or WebP, 5 MB max).';

  @override
  String get errorsImageTooLarge => 'Image too large (5 MB max).';

  @override
  String get errorsTooManyRequests => 'Too many attempts. Please wait a moment.';

  @override
  String get errorsInvalidAvailability => 'Invalid or overlapping hours.';

  @override
  String get errorsCategoryNotInProfile => 'Add this trade to your profile first.';

  @override
  String get errorsUnknownCity => 'This city isn’t available yet.';

  @override
  String get errorsUnknownDistrict => 'One of the neighbourhoods isn’t in this city.';

  @override
  String get appName => 'Maalem';

  @override
  String get appRetry => 'Try again';

  @override
  String get appRequired => 'Required';

  @override
  String get appTooShort => 'Too short';

  @override
  String get appSignInToBook => 'Log in to see and follow your bookings.';

  @override
  String get appSignInToMessage => 'Log in to talk with professionals.';

  @override
  String get appSignInToAccount => 'Log in to manage your account.';

  @override
  String get appTabExplore => 'Explore';

  @override
  String get appTabPro => 'Pro area';

  @override
  String get appTabAccount => 'Account';

  @override
  String get appUnsavedChanges => 'Leave without saving?';

  @override
  String get appDiscard => 'Leave';

  @override
  String get errorsNetwork => 'Maalem can’t be reached. Check your connection.';

  @override
  String get authRoleCustomer => 'I need a pro';

  @override
  String get authRoleCustomerText => 'Book and pay online';

  @override
  String get authRoleProvider => 'I am a pro';

  @override
  String get authRoleProviderText => 'Get requests';

  @override
  String get authCity => 'Your city';

  @override
  String get proStep1 => 'Your trade';

  @override
  String get proStep1Text => 'One minute to start.';

  @override
  String get proStep2 => 'Services and hours';

  @override
  String get proStep2Text => 'Your prices, days and photos.';

  @override
  String get proStep3 => 'Going live';

  @override
  String get proStep3Text => 'Our team checks, then requests come in.';

  @override
  String get proHeadlineExample => 'E.g. plumber in Casablanca for 10 years';

  @override
  String get proCorrectProfile => 'Correct my profile';

  @override
  String get proSendAgain => 'Send it again';

  @override
  String proStepsDone(int done, int all) {
    return '$done of $all';
  }

  @override
  String get proNoRequests => 'No new requests. They come here and as a notification.';

  @override
  String get errorsAccountSuspended => 'This account is suspended. Contact support to know more.';

  @override
  String get appTabHome => 'Home';

  @override
  String get appWelcome => 'What brings you here?';

  @override
  String get appHaveAccount => 'I already have an account';

  @override
  String get appChangeLater => 'You can change this later, in your account.';

  @override
  String get appSeeAsCustomerText => 'See the app as a customer.';

  @override
  String get appBackToProText => 'Requests, hours and earnings.';

  @override
  String get appShowPassword => 'Show the password';

  @override
  String get appHidePassword => 'Hide the password';
}
