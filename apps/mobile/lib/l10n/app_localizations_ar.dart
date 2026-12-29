// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get navSearch => 'ابحث عن مهني';

  @override
  String get navBookings => 'حجوزاتي';

  @override
  String get navMessages => 'الرسائل';

  @override
  String get navNotifications => 'الإشعارات';

  @override
  String get navAccount => 'حسابي';

  @override
  String get navPro => 'فضاء المهنيين';

  @override
  String get navStaff => 'الإدارة';

  @override
  String get navLogin => 'تسجيل الدخول';

  @override
  String get navRegister => 'إنشاء حساب';

  @override
  String get navLogout => 'تسجيل الخروج';

  @override
  String get navLanguage => 'اللغة';

  @override
  String get navMenu => 'القائمة';

  @override
  String get commonSave => 'حفظ';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonBack => 'رجوع';

  @override
  String get commonConfirm => 'تأكيد';

  @override
  String get commonSend => 'إرسال';

  @override
  String get commonDelete => 'حذف';

  @override
  String get commonAdd => 'إضافة';

  @override
  String get commonEdit => 'تعديل';

  @override
  String get commonSeeAll => 'عرض الكل';

  @override
  String get commonFrom => 'ابتداءً من';

  @override
  String get commonFree => 'مجاني';

  @override
  String get commonVerified => 'موثّق';

  @override
  String commonReviews(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n تقييم',
      many: '$n تقييمًا',
      few: '$n تقييمات',
      two: 'تقييمان',
      one: 'تقييم واحد',
      zero: 'لا تقييمات بعد',
    );
    return '$_temp0';
  }

  @override
  String commonJobs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n خدمة منجزة',
      few: '$n خدمات منجزة',
      two: 'خدمتان منجزتان',
      one: 'خدمة منجزة واحدة',
      zero: 'لا خدمات منجزة بعد',
    );
    return '$_temp0';
  }

  @override
  String commonYears(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n سنة خبرة',
      few: '$n سنوات خبرة',
      two: 'سنتان من الخبرة',
      one: 'سنة خبرة واحدة',
      zero: 'أقل من سنة خبرة',
    );
    return '$_temp0';
  }

  @override
  String commonMinutes(int n) {
    return '$n دقيقة';
  }

  @override
  String get commonOptional => 'اختياري';

  @override
  String get commonSaved => 'تم الحفظ.';

  @override
  String get commonNone => 'لا شيء';

  @override
  String get commonTotal => 'المجموع';

  @override
  String get commonStatus => 'الحالة';

  @override
  String get commonDate => 'التاريخ';

  @override
  String get commonPrevious => 'السابق';

  @override
  String get commonNext => 'التالي';

  @override
  String commonPage(int n) {
    return 'صفحة $n';
  }

  @override
  String get unitsFixed => 'ثمن ثابت';

  @override
  String get unitsHourly => '/ ساعة';

  @override
  String get unitsPerSqm => '/ م²';

  @override
  String get unitsOnQuote => 'حسب العرض';

  @override
  String get statusPending => 'في انتظار المهني';

  @override
  String get statusAwaitingPayment => 'في انتظار الدفع';

  @override
  String get statusConfirmed => 'مؤكد';

  @override
  String get statusInProgress => 'قيد الإنجاز';

  @override
  String get statusCompleted => 'منتهٍ';

  @override
  String get statusDisputed => 'نزاع قائم';

  @override
  String get statusCancelled => 'ملغى';

  @override
  String get statusDeclined => 'مرفوض';

  @override
  String get statusExpired => 'منتهي الصلاحية';

  @override
  String get statusRefunded => 'مسترجع';

  @override
  String get kindService => 'خدمة';

  @override
  String get kindConsultation => 'استشارة';

  @override
  String get homeTitle => 'مهنيون موثوقون بالقرب منك';

  @override
  String get homeSubtitle => 'رصاصون، كهربائيون، صباغون، تقنيون… في كل أنحاء المغرب. قارن واحجز وادفع بأمان.';

  @override
  String get homeSearchPlaceholder => 'مثال: تسرب الماء، مكيف، صباغة…';

  @override
  String get homeSearchButton => 'بحث';

  @override
  String get homeCities => 'معلم في مدينتك';

  @override
  String get homeCategories => 'الخدمات الأكثر طلبا';

  @override
  String get homeTopPros => 'مهنيون موصى بهم';

  @override
  String get homeHow => 'كيف تعمل المنصة';

  @override
  String get homeStep1 => 'صف حاجتك';

  @override
  String get homeStep1Text => 'اختر خدمة أو اطلب استشارة بثمن مناسب لتشخيص المشكلة.';

  @override
  String get homeStep2 => 'اختر المهني';

  @override
  String get homeStep2Text => 'قارن التقييمات والأثمنة والمواعيد المتاحة للمهنيين في حيّك.';

  @override
  String get homeStep3 => 'ادفع بأمان';

  @override
  String get homeStep3Text => 'يظهر الثمن الإجمالي قبل الدفع، ولا يتوصل المهني بأجره إلا بعد إنجاز العمل.';

  @override
  String get homeBecomePro => 'هل أنت حرفي أو تقني؟';

  @override
  String get homeBecomeProText => 'أنشئ ملفك مجانا، حدد أثمنتك واستقبل طلبات الزبناء في مدينتك.';

  @override
  String get homeBecomeProCta => 'انضم كمهني إلى معلم';

  @override
  String get searchTitle => 'ابحث عن مهني';

  @override
  String get searchCategory => 'الخدمة';

  @override
  String get searchCity => 'المدينة';

  @override
  String get searchAllCities => 'كل المغرب';

  @override
  String get searchAllCategories => 'جميع الخدمات';

  @override
  String get searchDistrict => 'الحي';

  @override
  String get searchAllDistricts => 'كل المدينة';

  @override
  String get searchKeywords => 'كلمات البحث';

  @override
  String get searchSort => 'ترتيب حسب';

  @override
  String get searchSortRecommended => 'الموصى بهم';

  @override
  String get searchSortRating => 'الأعلى تقييما';

  @override
  String get searchSortPrice => 'الأقل ثمنا';

  @override
  String get searchSortReviews => 'الأكثر تقييمات';

  @override
  String get searchSortNewest => 'الجدد';

  @override
  String get searchMinRating => 'أدنى تقييم';

  @override
  String get searchMaxPrice => 'أقصى ثمن (درهم)';

  @override
  String get searchAvailableOn => 'متاح يوم';

  @override
  String get searchConsultations => 'يقدم استشارات';

  @override
  String get searchVerified => 'هوية موثقة';

  @override
  String get searchApply => 'تصفية';

  @override
  String searchResults(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n مهني',
      few: '$n مهنيين',
      two: 'مهنيان',
      one: 'مهني واحد',
      zero: 'لا يوجد مهنيون',
    );
    return '$_temp0';
  }

  @override
  String get searchEmpty => 'لا يوجد حاليا مهني يطابق هذه المعايير.';

  @override
  String get providerAbout => 'نبذة';

  @override
  String get providerServices => 'الخدمات والأثمنة';

  @override
  String get providerPortfolio => 'أعمال سابقة';

  @override
  String get providerReviews => 'آراء الزبناء';

  @override
  String get providerHours => 'أوقات العمل';

  @override
  String get providerDistricts => 'مناطق التدخل';

  @override
  String get providerWholeCity => 'كل المدينة';

  @override
  String get providerBook => 'احجز';

  @override
  String get providerConsult => 'اطلب استشارة';

  @override
  String providerConsultationPrice(String price) {
    return 'الاستشارة: $price';
  }

  @override
  String get providerConsultationHint => 'يقيّم المهني مشكلتك ويرسل لك عرض ثمن قبل بدء الأشغال.';

  @override
  String get providerMessage => 'أرسل رسالة';

  @override
  String get providerMessagePlaceholder => 'السلام عليكم، أود أن أعرف…';

  @override
  String providerMemberSince(String date) {
    return 'عضو منذ $date';
  }

  @override
  String get providerLanguages => 'اللغات';

  @override
  String get providerNoReviews => 'لا توجد تقييمات بعد.';

  @override
  String get providerReplyFrom => 'رد المهني';

  @override
  String get providerClosed => 'مغلق';

  @override
  String bookTitle(String name) {
    return 'احجز مع $name';
  }

  @override
  String bookConsultationTitle(String name) {
    return 'استشارة مع $name';
  }

  @override
  String get bookService => 'الخدمة';

  @override
  String get bookCategory => 'المجال';

  @override
  String get bookQuantityHours => 'عدد الساعات';

  @override
  String get bookQuantitySqm => 'المساحة (م²)';

  @override
  String get bookSlot => 'اختر موعدا';

  @override
  String get bookNoSlots => 'لا توجد مواعيد متاحة في هذه الأيام.';

  @override
  String get bookEarlier => 'الأيام السابقة';

  @override
  String get bookLater => 'الأيام التالية';

  @override
  String get bookDistrict => 'الحي';

  @override
  String get bookAddress => 'العنوان';

  @override
  String get bookAddressDetails => 'تفاصيل إضافية (الطابق، علامة…)';

  @override
  String get bookAddressPrivacy => 'لا يظهر عنوانك الدقيق للمهني إلا بعد قبول الطلب.';

  @override
  String get bookDescription => 'صف المشكلة';

  @override
  String get bookDescriptionHint => 'كلما كان الوصف دقيقا، كان رد المهني أسرع.';

  @override
  String get bookMode => 'نوع الاستشارة';

  @override
  String get bookOnSite => 'في عين المكان';

  @override
  String get bookRemote => 'بالهاتف / الفيديو';

  @override
  String get bookSummary => 'الملخص';

  @override
  String get bookPrice => 'ثمن المهني';

  @override
  String get bookFee => 'رسوم الخدمة';

  @override
  String get bookOnQuote => 'الثمن حسب العرض';

  @override
  String get bookOnQuoteHint => 'سيقترح المهني ثمنا عند قبول الطلب، ولا تدفع إلا إذا وافقت.';

  @override
  String bookFreeCancellation(int h) {
    return 'إلغاء مجاني حتى $h ساعة قبل الموعد.';
  }

  @override
  String get bookPayLater => 'لا تدفع إلا بعد قبول المهني للطلب.';

  @override
  String get bookSubmit => 'أرسل الطلب';

  @override
  String get bookLoginRequired => 'سجّل الدخول للحجز.';

  @override
  String get bookPickSlot => 'اختر موعدا.';

  @override
  String get bookingsTitle => 'حجوزاتي';

  @override
  String get bookingsActive => 'الجارية';

  @override
  String get bookingsPast => 'السابقة';

  @override
  String get bookingsEmpty => 'لا توجد حجوزات حاليا.';

  @override
  String bookingsWith(String name) {
    return 'مع $name';
  }

  @override
  String get bookingsReference => 'المرجع';

  @override
  String get bookingsWhen => 'الموعد';

  @override
  String get bookingsWhere => 'العنوان';

  @override
  String get bookingsDescription => 'طلبك';

  @override
  String get bookingsProviderNote => 'رسالة المهني';

  @override
  String get bookingsContact => 'التواصل';

  @override
  String bookingsPay(String amount) {
    return 'ادفع $amount';
  }

  @override
  String bookingsExpiresAt(String date) {
    return 'قبل $date';
  }

  @override
  String get bookingsCancel => 'إلغاء الحجز';

  @override
  String get bookingsCancelReason => 'السبب (اختياري)';

  @override
  String get bookingsCancelWarning => 'حسب شروط الإلغاء، قد تُطبق بعض الرسوم.';

  @override
  String get bookingsReview => 'أضف تقييما';

  @override
  String get bookingsRating => 'التقييم';

  @override
  String get bookingsComment => 'تعليق';

  @override
  String get bookingsSendReview => 'نشر التقييم';

  @override
  String get bookingsConfirmCompletion => 'أؤكد أن العمل قد أُنجز';

  @override
  String get bookingsConfirmCompletionHint =>
      'عندها يُحوَّل المبلغ إلى المهني. بدون تأكيد أو نزاع، يتم ذلك تلقائيا بعد انتهاء مهلة الشكاية.';

  @override
  String get bookingsDispute => 'الإبلاغ عن مشكلة';

  @override
  String get bookingsDisputeReason => 'السبب';

  @override
  String get bookingsDisputeDescription => 'اشرح ما حدث';

  @override
  String get bookingsOpenDispute => 'فتح نزاع';

  @override
  String get bookingsViewDispute => 'عرض النزاع';

  @override
  String get bookingsQuotes => 'عروض الأثمنة';

  @override
  String bookingsQuoteFrom(String title) {
    return 'عرض: $title';
  }

  @override
  String bookingsValidUntil(String date) {
    return 'صالح حتى $date';
  }

  @override
  String get bookingsAcceptQuote => 'قبول وحجز';

  @override
  String get bookingsDeclineQuote => 'رفض';

  @override
  String get bookingsChooseDate => 'التاريخ والساعة المرغوبين';

  @override
  String get bookingsFollowUp => 'خدمة بعد الاستشارة';

  @override
  String bookingsFromConsultation(String ref) {
    return 'بعد الاستشارة $ref';
  }

  @override
  String get bookingsHistory => 'السجل';

  @override
  String get bookingsPaymentSuccess => 'تم الدفع. حجزك مؤكد.';

  @override
  String get bookingsPaymentFailed => 'لم يتم الدفع. يمكنك المحاولة مرة أخرى.';

  @override
  String get bookingsPaymentPending => 'جارٍ التحقق من الدفع…';

  @override
  String get bookingsMessage => 'راسل المهني';

  @override
  String bookingsRefunded(String amount) {
    return 'تم استرجاع: $amount';
  }

  @override
  String get disputeReasonsNoShow => 'المهني لم يحضر';

  @override
  String get disputeReasonsPoorQuality => 'العمل غير متقن';

  @override
  String get disputeReasonsIncomplete => 'العمل غير مكتمل';

  @override
  String get disputeReasonsDamage => 'تسبب في أضرار';

  @override
  String get disputeReasonsOvercharge => 'طلب مبلغا إضافيا';

  @override
  String get disputeReasonsCustomerIssue => 'مشكلة مع الزبون';

  @override
  String get disputeReasonsOther => 'سبب آخر';

  @override
  String disputesTitle(String ref) {
    return 'نزاع · $ref';
  }

  @override
  String get disputesOpen => 'مفتوح';

  @override
  String get disputesUnderReview => 'قيد الدراسة';

  @override
  String get disputesResolved => 'تمت تسويته';

  @override
  String get disputesResolution => 'القرار';

  @override
  String get disputesFullRefund => 'استرجاع كامل';

  @override
  String get disputesPartialRefund => 'استرجاع جزئي';

  @override
  String get disputesRelease => 'تحويل المبلغ إلى المهني';

  @override
  String get disputesTeam => 'فريق معلم';

  @override
  String get disputesAddMessage => 'أضف رسالة أو توضيحا';

  @override
  String get messagesTitle => 'الرسائل';

  @override
  String get messagesEmpty => 'لا توجد محادثات.';

  @override
  String get messagesPlaceholder => 'رسالتك…';

  @override
  String get messagesYou => 'أنت';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notificationsEmpty => 'لا توجد إشعارات.';

  @override
  String get notificationsMarkAll => 'تعليم الكل كمقروء';

  @override
  String get accountTitle => 'حسابي';

  @override
  String get accountProfile => 'الملف الشخصي';

  @override
  String get accountFullName => 'الاسم الكامل';

  @override
  String get accountEmail => 'البريد الإلكتروني';

  @override
  String get accountPhone => 'الهاتف';

  @override
  String get accountLanguage => 'اللغة';

  @override
  String get accountPassword => 'كلمة المرور';

  @override
  String get accountCurrentPassword => 'كلمة المرور الحالية';

  @override
  String get accountNewPassword => 'كلمة المرور الجديدة';

  @override
  String get accountChangePassword => 'تغيير كلمة المرور';

  @override
  String get accountPasswordChanged => 'تم تغيير كلمة المرور. أعد تسجيل الدخول على أجهزتك الأخرى.';

  @override
  String get accountPayments => 'مدفوعاتي';

  @override
  String get accountReviews => 'تقييماتي';

  @override
  String get accountLogoutAll => 'تسجيل الخروج من جميع الأجهزة';

  @override
  String get accountDanger => 'منطقة حساسة';

  @override
  String get accountDeleteAccount => 'حذف حسابي';

  @override
  String get accountDeleteHint => 'سيتم إخفاء هوية بياناتك الشخصية. يجب إنهاء الحجوزات الجارية أولا.';

  @override
  String get authLoginTitle => 'تسجيل الدخول';

  @override
  String get authRegisterTitle => 'إنشاء حساب';

  @override
  String get authEmail => 'البريد الإلكتروني';

  @override
  String get authPassword => 'كلمة المرور';

  @override
  String get authPasswordHint => '8 أحرف على الأقل، وتجنب كلمات المرور الشائعة.';

  @override
  String get authFullName => 'الاسم الكامل';

  @override
  String get authPhone => 'الهاتف (06…)';

  @override
  String get authLogin => 'دخول';

  @override
  String get authRegister => 'إنشاء حسابي';

  @override
  String get authNoAccount => 'ليس لديك حساب؟';

  @override
  String get authHaveAccount => 'لديك حساب؟';

  @override
  String get authTerms => 'بإنشاء حساب، فإنك توافق على شروط استخدام معلم.';

  @override
  String get authForgot => 'نسيت كلمة المرور؟';

  @override
  String get authForgotTitle => 'نسيت كلمة المرور';

  @override
  String get authForgotIntro => 'أدخل البريد الإلكتروني لحسابك، وسنرسل إليك رابطًا لاختيار كلمة مرور جديدة.';

  @override
  String get authSendLink => 'إرسال الرابط';

  @override
  String authLinkSent(String email) {
    return 'إذا كان للعنوان $email حساب، فقد أرسلنا إليه الرابط الآن.';
  }

  @override
  String get authLinkSentHint => 'الرابط صالح لمدة ساعة. لم يصلك شيء؟ تحقّق من البريد غير المرغوب فيه.';

  @override
  String get authBackToLogin => 'العودة إلى تسجيل الدخول';

  @override
  String get proDashboard => 'لوحة التحكم';

  @override
  String get proBookings => 'الطلبات';

  @override
  String get proServices => 'الخدمات';

  @override
  String get proAvailability => 'المواعيد';

  @override
  String get proProfile => 'الملف المهني';

  @override
  String get proEarnings => 'المداخيل';

  @override
  String get proReviews => 'التقييمات';

  @override
  String get proOnboardingTitle => 'انضم كمهني إلى معلم';

  @override
  String get proOnboardingIntro => 'أخبرنا بالأساسيات. وتكمل الباقي لاحقا على مهلك.';

  @override
  String get proDisplayName => 'الاسم المعروض (أنت أو مقاولتك)';

  @override
  String get proCity => 'مدينتك';

  @override
  String get proHeadline => 'عنوان مختصر';

  @override
  String get proBio => 'تقديم';

  @override
  String get proCategories => 'مهنك';

  @override
  String get proDistricts => 'الأحياء التي تشتغل فيها';

  @override
  String get proDistrictsHint => 'لا تختر شيئا إذا كنت تتدخل في كل المدينة.';

  @override
  String get proYears => 'سنوات الخبرة';

  @override
  String get proLanguages => 'اللغات';

  @override
  String get proAcceptsConsultations => 'أقدم استشارات (تشخيص / عرض ثمن)';

  @override
  String get proConsultationPrice => 'ثمن الاستشارة (درهم، 0 = مجانية)';

  @override
  String get proConsultationMode => 'نوع الاستشارة';

  @override
  String get proConsultationDuration => 'مدة الاستشارة (دقائق)';

  @override
  String get proBoth => 'في عين المكان أو عن بعد';

  @override
  String get proCreate => 'إنشاء ملفي';

  @override
  String get proStatusPending => 'ملفك قيد المراجعة من طرف فريق معلم. جهّز خدماتك وأوقاتك في هذه الأثناء.';

  @override
  String get proStatusApproved => 'ملفك منشور.';

  @override
  String get proStatusSuspended => 'ملفك موقوف. تواصل مع الدعم.';

  @override
  String get proStatusRejected => 'لم يتم قبول ملفك. صحّح ما ورد في رسالة الفريق ثم أرسله من جديد.';

  @override
  String get proPendingRequests => 'طلبات جديدة';

  @override
  String get proAwaitingPayment => 'في انتظار الدفع';

  @override
  String get proUpcoming => 'القادمة';

  @override
  String get proCompleted => 'المنتهية';

  @override
  String get proOpenDisputes => 'النزاعات';

  @override
  String get proChecklist => 'أكمل ملفك';

  @override
  String get proCheckBio => 'أضف تقديما';

  @override
  String get proCheckAvatar => 'أضف صورة';

  @override
  String get proCheckServices => 'أضف خدمة واحدة على الأقل';

  @override
  String get proCheckAvailability => 'حدد أوقات عملك';

  @override
  String get proCheckPortfolio => 'اعرض أعمالك';

  @override
  String get proCheckPayoutAccount => 'أضف رقم حسابك البنكي (RIB) لتتوصل بمداخيلك';

  @override
  String get proHeld => 'محجوزة (أشغال جارية)';

  @override
  String get proAvailable => 'متاحة';

  @override
  String get proPayoutPending => 'تحويل مطلوب';

  @override
  String get proPaidOut => 'تم تحويلها';

  @override
  String get proRequestPayout => 'طلب تحويل';

  @override
  String proPayoutMin(String amount) {
    return 'الحد الأدنى: $amount';
  }

  @override
  String get proPayouts => 'التحويلات';

  @override
  String get proEarningsList => 'التفاصيل حسب الحجز';

  @override
  String get proCommission => 'العمولة';

  @override
  String get proNet => 'الصافي لك';

  @override
  String get proPayoutAccount => 'الحساب البنكي';

  @override
  String get proAccountHolder => 'صاحب الحساب';

  @override
  String get proRib => 'RIB (24 رقما)';

  @override
  String proRibSaved(String last4) {
    return 'RIB مسجل ينتهي بـ $last4';
  }

  @override
  String get proAddService => 'إضافة خدمة';

  @override
  String get proServiceTitle => 'اسم الخدمة';

  @override
  String get proServiceDescription => 'الوصف';

  @override
  String get proPricingUnit => 'طريقة التسعير';

  @override
  String get proPrice => 'الثمن (درهم)';

  @override
  String get proDuration => 'المدة التقديرية (دقائق)';

  @override
  String get proActive => 'ظاهرة';

  @override
  String get proHidden => 'مخفية';

  @override
  String get proWeeklyHours => 'أوقات العمل الأسبوعية';

  @override
  String get proHoursHint => 'حدد فترات عملك. لا يمكن للزبناء الحجز إلا خلالها.';

  @override
  String get proAddPeriod => 'إضافة فترة';

  @override
  String get proTimeOff => 'الغياب والعطل';

  @override
  String get proAddTimeOff => 'حجب فترة';

  @override
  String get proStart => 'البداية';

  @override
  String get proEnd => 'النهاية';

  @override
  String get proReason => 'السبب';

  @override
  String get proAvatar => 'صورة الملف';

  @override
  String get proPortfolio => 'الأعمال السابقة';

  @override
  String get proAddPhoto => 'إضافة صورة';

  @override
  String get proCaption => 'وصف الصورة';

  @override
  String get proAccept => 'قبول';

  @override
  String get proAcceptPrice => 'ثمنك (درهم)';

  @override
  String get proAcceptNote => 'رسالة إلى الزبون (اختياري)';

  @override
  String get proDecline => 'رفض';

  @override
  String get proDeclineReason => 'سبب الرفض';

  @override
  String get proStartJob => 'بدء العمل';

  @override
  String get proCompleteJob => 'تعليم كمنتهٍ';

  @override
  String get proCompleteNote => 'تقرير (اختياري)';

  @override
  String get proSendQuote => 'إرسال عرض ثمن';

  @override
  String get proQuoteTitle => 'الأشغال المقترحة';

  @override
  String get proQuoteAmount => 'المبلغ (درهم)';

  @override
  String get proQuoteDuration => 'المدة التقديرية (دقائق)';

  @override
  String get proQuoteValidity => 'الصلاحية (أيام)';

  @override
  String get proCustomer => 'الزبون';

  @override
  String get proAddressHidden => 'يظهر العنوان بعد القبول';

  @override
  String get proReply => 'رد';

  @override
  String get proReplyPlaceholder => 'ردك العلني…';

  @override
  String get languageNamesAr => 'العربية / الدارجة';

  @override
  String get languageNamesFr => 'الفرنسية';

  @override
  String get languageNamesEs => 'الإسبانية';

  @override
  String get languageNamesEn => 'الإنجليزية';

  @override
  String get languageNamesZgh => 'الأمازيغية';

  @override
  String get earningStatusHeld => 'محجوز';

  @override
  String get earningStatusAvailable => 'متاح';

  @override
  String get earningStatusPaidOut => 'مدفوع';

  @override
  String get earningStatusReversed => 'ملغى (مسترجع)';

  @override
  String get payoutStatusRequested => 'مطلوب';

  @override
  String get payoutStatusPaid => 'منفَّذ';

  @override
  String get payoutStatusRejected => 'مرفوض';

  @override
  String get providerStatusPending => 'في انتظار المراجعة';

  @override
  String get providerStatusApproved => 'منشور';

  @override
  String get providerStatusSuspended => 'موقوف';

  @override
  String get providerStatusRejected => 'مرفوض';

  @override
  String get proAreaViewPublic => 'عرض ملفي العام';

  @override
  String get proAreaRating => 'متوسط التقييم';

  @override
  String get proAreaNoServices => 'لا توجد خدمات بعد.';

  @override
  String get proAreaNoTimeOff => 'لا توجد غيابات مبرمجة.';

  @override
  String get proAreaNoReviews => 'لا توجد تقييمات بعد.';

  @override
  String get proAreaNoEarnings => 'لا توجد مداخيل بعد.';

  @override
  String get proAreaNoPayouts => 'لا توجد تحويلات.';

  @override
  String get proAreaPayoutRequested => 'تم طلب التحويل. ستتم معالجته خلال يومي عمل.';

  @override
  String get proAreaPayoutAccountMissing => 'أضف رقم حسابك البنكي (RIB) في ملفك لتتوصل بالتحويلات.';

  @override
  String get proAreaDay => 'اليوم';

  @override
  String get proAreaPeriods => 'الفترات';

  @override
  String get proAreaClosedDay => 'راحة';

  @override
  String get proAreaSave => 'حفظ أوقات العمل';

  @override
  String get proAreaRemove => 'إزالة';

  @override
  String get proAreaDeletePhoto => 'حذف الصورة';

  @override
  String get proAreaChangeAvatar => 'تغيير الصورة';

  @override
  String get proAreaUploadHint => 'JPEG أو PNG أو WebP، 5 ميغابايت كحد أقصى.';

  @override
  String get proAreaGross => 'المبلغ';

  @override
  String proAreaRepliedOn(String date) {
    return 'تم نشر الرد في $date';
  }

  @override
  String get proAreaFilterPending => 'للمعالجة';

  @override
  String get proAreaConsultation => 'الاستشارات';

  @override
  String get proAreaMinutesShort => 'دقيقة';

  @override
  String get weekdays0 => 'الإثنين';

  @override
  String get weekdays1 => 'الثلاثاء';

  @override
  String get weekdays2 => 'الأربعاء';

  @override
  String get weekdays3 => 'الخميس';

  @override
  String get weekdays4 => 'الجمعة';

  @override
  String get weekdays5 => 'السبت';

  @override
  String get weekdays6 => 'الأحد';

  @override
  String get errorsGeneric => 'حدث خطأ. حاول مرة أخرى.';

  @override
  String get errorsNotFound => 'غير موجود.';

  @override
  String get errorsForbidden => 'غير مسموح.';

  @override
  String get errorsNotAuthenticated => 'سجّل الدخول للمتابعة.';

  @override
  String get errorsValidationError => 'بعض الحقول غير صحيحة.';

  @override
  String get errorsInvalidCredentials => 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get errorsEmailTaken => 'يوجد حساب بهذا البريد الإلكتروني.';

  @override
  String get errorsWeakPassword => 'كلمة المرور ضعيفة.';

  @override
  String get errorsSlotUnavailable => 'هذا الموعد لم يعد متاحا. اختر موعدا آخر.';

  @override
  String get errorsDistrictNotServed => 'هذا المهني لا يشتغل في هذا الحي.';

  @override
  String get errorsProviderUnavailable => 'هذا المهني لا يقبل الحجوزات حاليا.';

  @override
  String get errorsCannotBookYourself => 'لا يمكنك حجز خدماتك.';

  @override
  String get errorsAmountRequired => 'حدد ثمنا لقبول هذا الطلب.';

  @override
  String get errorsTooEarly => 'من المبكر القيام بهذا الإجراء.';

  @override
  String get errorsInvalidState => 'هذا الإجراء لم يعد ممكنا.';

  @override
  String get errorsPayoutBelowMinimum => 'المبلغ المتاح أقل من الحد الأدنى للتحويل.';

  @override
  String get errorsPayoutAccountMissing => 'أضف رقم حسابك البنكي قبل طلب التحويل.';

  @override
  String get errorsInvalidRib => 'رقم RIB المغربي يتكون من 24 رقما.';

  @override
  String get errorsConsultationPriceTooHigh => 'ثمن الاستشارة مرتفع جدا لهذه المهن.';

  @override
  String get errorsDisputeWindowClosed => 'انتهت مهلة الإبلاغ عن مشكلة.';

  @override
  String get errorsAlreadyReviewed => 'لقد قمت بالتقييم من قبل.';

  @override
  String get errorsInvalidImage => 'صورة غير صالحة (JPEG أو PNG أو WebP، 5 ميغا كحد أقصى).';

  @override
  String get errorsImageTooLarge => 'الصورة كبيرة جدا (5 ميغا كحد أقصى).';

  @override
  String get errorsTooManyRequests => 'محاولات كثيرة. انتظر قليلا.';

  @override
  String get errorsInvalidAvailability => 'فترات غير صحيحة أو متداخلة.';

  @override
  String get errorsCategoryNotInProfile => 'أضف هذه المهنة إلى ملفك أولا.';

  @override
  String get errorsUnknownCity => 'هذه المدينة غير متوفرة بعد.';

  @override
  String get errorsUnknownDistrict => 'أحد الأحياء لا ينتمي إلى هذه المدينة.';

  @override
  String get appName => 'معلم';

  @override
  String get appRetry => 'إعادة المحاولة';

  @override
  String get appRequired => 'حقل إلزامي';

  @override
  String get appTooShort => 'قصير جدًا';

  @override
  String get appSignInToBook => 'سجّل الدخول لرؤية حجوزاتك ومتابعتها.';

  @override
  String get appSignInToMessage => 'سجّل الدخول للتواصل مع المهنيين.';

  @override
  String get appSignInToAccount => 'سجّل الدخول لإدارة حسابك.';

  @override
  String get appTabExplore => 'استكشاف';

  @override
  String get appTabPro => 'فضاء المهني';

  @override
  String get appTabAccount => 'الحساب';

  @override
  String get appUnsavedChanges => 'المغادرة دون حفظ؟';

  @override
  String get appDiscard => 'مغادرة';

  @override
  String get errorsNetwork => 'تعذّر الاتصال بمعلم. تحقّق من اتصالك بالإنترنت.';

  @override
  String get authRoleCustomer => 'أبحث عن مهني';

  @override
  String get authRoleCustomerText => 'الحجز والدفع عبر الإنترنت';

  @override
  String get authRoleProvider => 'أنا مهني';

  @override
  String get authRoleProviderText => 'تلقي الطلبات';

  @override
  String get authCity => 'مدينتك';

  @override
  String get proStep1 => 'مهنتك';

  @override
  String get proStep1Text => 'دقيقة واحدة للبدء.';

  @override
  String get proStep2 => 'الخدمات والأوقات';

  @override
  String get proStep2Text => 'أثمنتك وأيامك وصورك.';

  @override
  String get proStep3 => 'النشر';

  @override
  String get proStep3Text => 'يراجع فريقنا ملفك ثم تصلك الطلبات.';

  @override
  String get proHeadlineExample => 'مثال: سباك في الدار البيضاء منذ 10 سنوات';

  @override
  String get proCorrectProfile => 'تصحيح ملفي';

  @override
  String get proSendAgain => 'إرساله من جديد';

  @override
  String proStepsDone(int done, int all) {
    return '$done من $all';
  }

  @override
  String get proNoRequests => 'لا طلبات جديدة. ستصلك هنا وعبر الإشعارات.';

  @override
  String get errorsAccountSuspended => 'هذا الحساب موقوف. تواصل مع الدعم لمعرفة المزيد.';

  @override
  String get appTabHome => 'الرئيسية';

  @override
  String get appWelcome => 'ما الذي جاء بك؟';

  @override
  String get appHaveAccount => 'لدي حساب بالفعل';

  @override
  String get appChangeLater => 'يمكنك التغيير لاحقًا من حسابك.';

  @override
  String get appSeeAsCustomerText => 'تصفح التطبيق كزبون.';

  @override
  String get appBackToProText => 'الطلبات والمواعيد والمداخيل.';

  @override
  String get appShowPassword => 'إظهار كلمة المرور';

  @override
  String get appHidePassword => 'إخفاء كلمة المرور';
}
