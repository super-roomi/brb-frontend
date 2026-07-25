// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'Maqast';

  @override
  String get actionCancel => 'إلغاء';

  @override
  String get actionSave => 'حفظ';

  @override
  String get actionDone => 'تم';

  @override
  String get actionTryAgain => 'حاول مرة أخرى';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navBookings => 'حجوزاتي';

  @override
  String get navProfile => 'حسابي';

  @override
  String get loginTagline => 'كرسيك\nبانتظارك.';

  @override
  String get loginSubtitle =>
      'احجز مع أمهر الحلاقين في المدينة خلال ثوانٍ. سجّل الدخول بحساب Google الخاص بك.';

  @override
  String get continueWithGoogle => 'المتابعة بحساب Google';

  @override
  String get signingIn => 'جارٍ تسجيل الدخول…';

  @override
  String get testLoginButton => 'دخول تجريبي (للمطورين)';

  @override
  String get googleSignInFailed =>
      'فشل تسجيل الدخول بواسطة Google. حاول مرة أخرى.';

  @override
  String get appleSignInFailed =>
      'فشل تسجيل الدخول بواسطة Apple. حاول مرة أخرى.';

  @override
  String get googleSignInHelp =>
      'نستخدم حساب Google الخاص بك لتسجيل الدخول فقط.';

  @override
  String get serverUnreachable => 'تعذّر الوصول إلى الخادم. تحقق من اتصالك.';

  @override
  String homeGreeting1(Object name) {
    return 'مرحبًا بعودتك،\n$name';
  }

  @override
  String homeGreeting2(Object name) {
    return 'تبدو أنيقًا اليوم،\n$name';
  }

  @override
  String homeGreeting3(Object name) {
    return 'جاهز لقصة شعر\nجديدة، $name؟';
  }

  @override
  String homeGreeting4(Object name) {
    return 'سعداء برؤيتك،\n$name';
  }

  @override
  String homeGreeting5(Object name) {
    return 'كرسيك بانتظارك،\n$name';
  }

  @override
  String get homeGreetingGuest => 'صديقي';

  @override
  String get searchHint => 'ابحث باسم المحل…';

  @override
  String get allCities => 'كل المدن';

  @override
  String get curatedForYou => 'مختارة لك';

  @override
  String get noShopsFound =>
      'لا توجد محلات مطابقة. جرّب مدينة أو كلمة بحث أخرى.';

  @override
  String get aboutShop => 'عن المحل';

  @override
  String get openingHours => 'ساعات العمل';

  @override
  String get closed => 'مغلق';

  @override
  String get servicesLabel => 'الخدمات';

  @override
  String get barbersLabel => 'الحلاقون';

  @override
  String get followUs => 'تابعنا';

  @override
  String get locationLabel => 'الموقع';

  @override
  String get openInMaps => 'افتح في الخرائط';

  @override
  String get reviewsLabel => 'التقييمات';

  @override
  String get writeReview => 'اكتب تقييماً';

  @override
  String get noReviews => 'لا توجد تقييمات بعد — كن أول من يقيّم بعد زيارتك.';

  @override
  String get bookNow => 'احجز الآن';

  @override
  String get featured => 'مميّز';

  @override
  String get ratingNew => 'جديد';

  @override
  String get bookAppointment => 'حجز موعد';

  @override
  String get selectService => 'اختر الخدمة';

  @override
  String get selectBarber => 'اختر الحلاق';

  @override
  String get anyAvailable => 'أي حلاق متاح';

  @override
  String get anyBarberSub => 'أول موعد متاح';

  @override
  String get selectDate => 'اختر التاريخ';

  @override
  String get selectTime => 'اختر الوقت';

  @override
  String get noFreeSlots => 'لا مواعيد متاحة في هذا اليوم — جرّب تاريخاً آخر.';

  @override
  String get pickTime => 'اختر وقتاً';

  @override
  String confirmAt(Object time) {
    return 'تأكيد · $time';
  }

  @override
  String get booking => 'جارٍ الحجز…';

  @override
  String get booked => 'تم الحجز!';

  @override
  String minutesShort(Object count) {
    return '$count دقيقة';
  }

  @override
  String withBarber(Object name) {
    return 'مع $name';
  }

  @override
  String get myBookings => 'حجوزاتي';

  @override
  String get upcoming => 'القادمة';

  @override
  String get history => 'السابقة';

  @override
  String get noUpcoming =>
      'لا مواعيد قادمة.\nاعثر على محل واحجز حلاقتك القادمة.';

  @override
  String get noHistory => 'لا مواعيد سابقة بعد.';

  @override
  String get cancelBooking => 'إلغاء الحجز؟';

  @override
  String cancelBookingBody(Object service, Object shop, Object time) {
    return '$service في $shop، $time.';
  }

  @override
  String get keepIt => 'الإبقاء عليه';

  @override
  String get cancelBookingConfirm => 'إلغاء الحجز';

  @override
  String get statusConfirmed => 'مؤكّد';

  @override
  String get statusCompleted => 'مكتمل';

  @override
  String get statusCancelled => 'ملغي';

  @override
  String get statusPending => 'قيد الانتظار';

  @override
  String get statusDeclined => 'مرفوض';

  @override
  String get awaitingApproval => 'بانتظار موافقة الحلاق';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get noNotifications => 'لا إشعارات بعد.';

  @override
  String get tabToday => 'اليوم';

  @override
  String get tabRequests => 'الطلبات';

  @override
  String get tabStats => 'الإحصائيات';

  @override
  String get tabCustomers => 'الزبائن';

  @override
  String get noAppointmentsToday => 'لا مواعيد اليوم.';

  @override
  String get appointmentDone => 'منجز';

  @override
  String get autoApprove => 'قبول الطلبات تلقائياً';

  @override
  String get autoApproveHint => 'تُؤكَّد طلبات الحجز الجديدة تلقائياً.';

  @override
  String get accept => 'قبول';

  @override
  String get decline => 'رفض';

  @override
  String get noRequests => 'لا طلبات معلّقة حالياً.';

  @override
  String visitsCount(Object count) {
    return '$count زيارة';
  }

  @override
  String lastVisit(Object date) {
    return 'آخر زيارة $date';
  }

  @override
  String get noCustomersYet => 'لا زبائن بعد.';

  @override
  String get requestDecided => 'تم';

  @override
  String get writeReviewTitle => 'اكتب تقييماً';

  @override
  String get reviewGateNote => 'التقييم متاح للعملاء الذين أتمّوا زيارة.';

  @override
  String get reviewHint => 'كيف كانت الحلاقة والخدمة والأجواء؟';

  @override
  String get submitReview => 'إرسال التقييم';

  @override
  String get submitting => 'جارٍ الإرسال…';

  @override
  String get reviewTooShort => 'أخبر الآخرين قليلاً عن زيارتك.';

  @override
  String get profileTitle => 'حسابي';

  @override
  String get welcome => 'مرحباً';

  @override
  String get editName => 'تعديل الاسم';

  @override
  String get yourName => 'اسمك';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get signOutQuestion => 'تسجيل الخروج؟';

  @override
  String get stay => 'البقاء';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get deleteAccountBody =>
      'سيؤدي هذا إلى حذف حسابك وحجوزاتك وتقييماتك نهائيًا. لا يمكن التراجع عن ذلك.';

  @override
  String get deleteAccountConfirm => 'حذف';

  @override
  String get deleteAccountFailed => 'تعذّر حذف حسابك. حاول مرة أخرى.';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get termsOfService => 'شروط الخدمة';

  @override
  String get language => 'اللغة';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageKurdish => 'کوردی';

  @override
  String get barberDashboard => 'لوحة الحلاق';

  @override
  String get barberArea => 'الحلاق';

  @override
  String get openBarberDashboard => 'فتح لوحة الحلاق';

  @override
  String workingAt(Object shop) {
    return 'يعمل في $shop';
  }

  @override
  String get totalCuts => 'إجمالي الحلاقات';

  @override
  String get totalEarnings => 'إجمالي الأرباح';

  @override
  String get todayBookings => 'اليوم';

  @override
  String get upcomingBookings => 'القادمة';

  @override
  String get recentCuts => 'أحدث الحلاقات';

  @override
  String get noRecentCuts => 'لا حلاقات بعد.';

  @override
  String get weekday0 => 'الأحد';

  @override
  String get weekday1 => 'الاثنين';

  @override
  String get weekday2 => 'الثلاثاء';

  @override
  String get weekday3 => 'الأربعاء';

  @override
  String get weekday4 => 'الخميس';

  @override
  String get weekday5 => 'الجمعة';

  @override
  String get weekday6 => 'السبت';

  @override
  String currencyIqd(Object amount) {
    return '$amount د.ع';
  }

  @override
  String get timeAm => 'صباحًا';

  @override
  String get timePm => 'مساءً';

  @override
  String get barberOfWeek => 'حلاق الأسبوع';

  @override
  String get quickBook => 'حجز سريع';

  @override
  String get quickBookSubtitle => 'أقرب الصالونات · حجز بنقرة واحدة';

  @override
  String get quickBookTitle => 'الحجز السريع';

  @override
  String get quickBookNoShops => 'لا توجد صالونات متاحة للحجز السريع حالياً.';

  @override
  String get noShopsInRadius => 'لا توجد صالونات خلال ٣ كم منك.';

  @override
  String get browseAllShops => 'تصفّح كل الصالونات';

  @override
  String get findingNearby => 'جارٍ البحث عن صالونات قريبة منك…';

  @override
  String get youreBooking => 'أنت تحجز';

  @override
  String get otherShopsNearby => 'صالونات أخرى قريبة';

  @override
  String get recommendedBadge => 'موصى به';

  @override
  String get book => 'احجز';

  @override
  String get customize => 'تخصيص';

  @override
  String get quickBookHint => 'الحلاق يؤكّد طلبك.';

  @override
  String get locationOffBanner =>
      'الموقع غير مفعّل — نعرض أفضل الصالونات بدلاً من الأقرب.';

  @override
  String get useMyLocation => 'استخدم موقعي';

  @override
  String distanceKm(Object km) {
    return '$km كم';
  }

  @override
  String distanceM(Object m) {
    return '$m م';
  }

  @override
  String get dayToday => 'اليوم';

  @override
  String get dayTomorrow => 'غداً';

  @override
  String get dayAfterTomorrow => 'بعد غد';
}
