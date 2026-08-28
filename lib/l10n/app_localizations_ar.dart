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
  String get browseWithoutAccount => 'أتصفح فقط';

  @override
  String get signInRequiredBody =>
      'أنشئ حساباً أو سجّل الدخول لحجز المواعيد وكتابة التقييمات ومتابعة زياراتك.';

  @override
  String get signInAction => 'تسجيل الدخول';

  @override
  String get signInForBookings => 'سجّل الدخول لعرض حجوزاتك.';

  @override
  String get signInForProfile => 'سجّل الدخول لإدارة حسابك.';

  @override
  String get errSlotTaken => 'هذا الوقت حُجز للتو. اختر موعداً آخر.';

  @override
  String get errOutsideHours => 'هذا الوقت خارج ساعات العمل.';

  @override
  String get errBookingNotLive =>
      'لم يعد بإمكان هذا الحجز الحصول على خصم الإحالة.';

  @override
  String get errAlreadyCancelled => 'لم يعد بالإمكان إلغاء هذا الحجز.';

  @override
  String get errAlreadyDecided => 'تمت معالجة هذا الطلب بالفعل.';

  @override
  String get errNameRejected =>
      'هذا الاسم غير مسموح به. من فضلك اختر اسماً آخر.';

  @override
  String get errNameAlreadySet => 'تم تعيين اسمك بالفعل.';

  @override
  String get errAlreadyInReferral => 'هذا الحجز جزء من إحالة بالفعل.';

  @override
  String get errNoReferral => 'هذا الحجز ليس جزءاً من إحالة.';

  @override
  String get errReferralCodeInvalid => 'هذا الرمز لم يعد صالحاً.';

  @override
  String get errReferralSelf => 'لا يمكنك استخدام رمزك الخاص.';

  @override
  String get errNotABarber => 'أنت غير مسجّل كحلاق.';

  @override
  String get errBadCredentials => 'بيانات الدخول غير صحيحة.';

  @override
  String get errSessionExpired => 'انتهت الجلسة. من فضلك سجّل الدخول من جديد.';

  @override
  String get errBusyRetry => 'الخدمة مشغولة. من فضلك حاول بعد لحظة.';

  @override
  String get errGeneric => 'حدث خطأ ما. من فضلك حاول من جديد.';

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
  String get sectionSupport => 'الدعم';

  @override
  String get sectionAccount => 'الحساب';

  @override
  String get welcome => 'مرحباً';

  @override
  String get yourName => 'اسمك';

  @override
  String get nameScreenTitle => 'ما اسمك؟';

  @override
  String get nameScreenBody =>
      'هكذا سيراك الحلاقون. يُضبط اسمك مرة واحدة ولا يمكن تغييره لاحقاً، فاختر الاسم الذي تريد الاحتفاظ به.';

  @override
  String get nameContinue => 'متابعة';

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
  String get month1 => 'كانون الثاني';

  @override
  String get month2 => 'شباط';

  @override
  String get month3 => 'آذار';

  @override
  String get month4 => 'نيسان';

  @override
  String get month5 => 'أيار';

  @override
  String get month6 => 'حزيران';

  @override
  String get month7 => 'تموز';

  @override
  String get month8 => 'آب';

  @override
  String get month9 => 'أيلول';

  @override
  String get month10 => 'تشرين الأول';

  @override
  String get month11 => 'تشرين الثاني';

  @override
  String get month12 => 'كانون الأول';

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

  @override
  String get nextUp => 'التالي';

  @override
  String get startingNow => 'الآن';

  @override
  String get inProgressLabel => 'جارٍ الآن';

  @override
  String startsInMin(Object count) {
    return 'بعد $count دقيقة';
  }

  @override
  String startsInHours(Object count) {
    return 'بعد $count ساعة';
  }

  @override
  String startsInDays(Object count) {
    return 'بعد $count يوم';
  }

  @override
  String get nothingLeftToday => 'لا مواعيد متبقية اليوم';

  @override
  String get declineQuestion => 'رفض هذا الطلب؟';

  @override
  String declineBody(Object customer, Object service) {
    return 'سيتم إبلاغ $customer بأن حجز $service لم يُقبل.';
  }

  @override
  String get expectedToday => 'المتوقّع اليوم';

  @override
  String get reservationsLabel => 'الحجوزات';

  @override
  String nDone(Object count) {
    return '$count مكتمل';
  }

  @override
  String get allClearToday => 'لا مواعيد متبقية';

  @override
  String get ifAllAccepted => 'عند قبول الكل';

  @override
  String get newRequests => 'طلبات جديدة';

  @override
  String get todaysReservations => 'حجوزات اليوم';

  @override
  String get avgPerCut => 'المتوسط لكل قصّة';

  @override
  String get pendingRequests => 'طلبات معلّقة';

  @override
  String get requestAccepted => 'تم قبول الطلب';

  @override
  String get requestDeclined => 'تم رفض الطلب';

  @override
  String get bringAFriend => 'أحضر صديقًا';

  @override
  String bringAFriendOffer(Object amount) {
    return 'تحصل أنت وصديقك على خصم $amount لكل منكما';
  }

  @override
  String get bringAFriendHow =>
      'شارك رمزك، احجزا معًا، ثم امسحا رمز الحلّاق في الصالون.';

  @override
  String get yourInviteCode => 'رمز الدعوة الخاص بك';

  @override
  String get shareCode => 'مشاركة الرمز';

  @override
  String get codeCopied => 'تم نسخ الرمز';

  @override
  String get haveACode => 'لديك رمز من صديق؟';

  @override
  String get enterCode => 'أدخل الرمز';

  @override
  String get joinWithCode => 'استخدم الرمز';

  @override
  String get friendJoined => 'انضم صديقك';

  @override
  String get waitingForFriend => 'بانتظار صديق يستخدم رمزك';

  @override
  String get scanAtShop => 'امسح الرمز في الصالون';

  @override
  String get scanBarberCode => 'امسح رمز الحلّاق';

  @override
  String get youScanned => 'تم المسح';

  @override
  String get friendScannedYet => 'بانتظار مسح صديقك';

  @override
  String get discountApplied => 'تم تطبيق الخصم';

  @override
  String discountEarned(Object amount) {
    return 'حصل كل منكما على خصم $amount';
  }

  @override
  String get referralVoided => 'هذا العرض لم يعد متاحًا';

  @override
  String get showThisCode => 'اعرض هذا على عملائك';

  @override
  String get referralCheckIn => 'تسجيل عرض أحضر صديقًا';

  @override
  String get qrRefreshes => 'يتم تحديث هذا الرمز تلقائيًا';

  @override
  String bothMustScan(Object amount) {
    return 'يمسح الصديقان هذا الرمز للحصول على خصم $amount لكل منهما';
  }

  @override
  String get youPay => 'تدفع';

  @override
  String wasPrice(Object amount) {
    return 'كان $amount';
  }

  @override
  String get bookForTwo => 'احجز لشخصين';

  @override
  String bookForTwoSub(Object amount) {
    return 'أنت وصديقك، خصم $amount لكل منكما';
  }

  @override
  String get yourCut => 'حلاقتك';

  @override
  String get friendsCut => 'حلاقة صديقك';

  @override
  String get friendsName => 'اسم الصديق (اختياري)';

  @override
  String get friendsNameHint => 'مثال: كروان';

  @override
  String doubleSummary(Object total, Object saved) {
    return 'حلاقتان · $total · وفّر $saved';
  }

  @override
  String confirmDouble(Object total) {
    return 'احجز الاثنين · $total';
  }

  @override
  String get doubleBooked => 'تم الحجز لشخصين!';

  @override
  String get doubleBadge => 'مزدوج';

  @override
  String get pickTwoServices => 'اختر خدمة لكل منكما';

  @override
  String get friendDeal => 'أحضر صديقًا';

  @override
  String amountOff(Object amount) {
    return 'خصم $amount';
  }

  @override
  String get limitedDeal => 'عرض محدود';

  @override
  String bookForTwoBanner(Object amount) {
    return 'احجز لشخصين ووفّر كل منكما $amount';
  }

  @override
  String appVersion(Object version) {
    return 'الإصدار $version';
  }

  @override
  String get doubleDealLabel => 'عرض أحضر صديقًا';

  @override
  String get yourCutLabel => 'أنت';

  @override
  String get totalForTwo => 'الإجمالي لشخصين';

  @override
  String get onboardingSkip => 'تخطٍ';

  @override
  String get onboardingNext => 'التالي';

  @override
  String get onboardingStart => 'لنبدأ';

  @override
  String get replayTour => 'إعادة الجولة التعريفية';

  @override
  String get obCustomer1Title => 'اعثر على صالونك';

  @override
  String get obCustomer1Body =>
      'ابحث في المدينة أو دعنا نختار أقرب الصالونات إليك.';

  @override
  String get obCustomer2Title => 'احجز خلال ثوانٍ';

  @override
  String get obCustomer2Body =>
      'اختر الخدمة والحلاق والوقت. الحلاق يؤكّد الحجز.';

  @override
  String get obCustomer3Title => 'أحضر صديقًا ووفّرا معًا';

  @override
  String get obCustomer3Body =>
      'احجزا حلاقتين معًا في الصالونات المشاركة ويحصل كل منكما على خصم.';

  @override
  String get obCustomer4Title => 'لا تفوّت موعدك';

  @override
  String get obCustomer4Body => 'كل حجوزاتك في مكان واحد، ونذكّرك قبل موعدك.';

  @override
  String get obBarber1Title => 'طلباتك';

  @override
  String get obBarber1Body =>
      'طلبات الحجز الجديدة تصل هنا. اقبلها أو ارفضها بنقرة واحدة.';

  @override
  String get obBarber2Title => 'يومك أمامك';

  @override
  String get obBarber2Body =>
      'شاهد مواعيد اليوم بالترتيب، أو فعّل القبول التلقائي ليؤكّدها عنك.';

  @override
  String get obBarber3Title => 'اعرف عملك';

  @override
  String get obBarber3Body =>
      'تابع حلاقاتك وأرباحك والزبائن الذين يعودون إليك.';
}
