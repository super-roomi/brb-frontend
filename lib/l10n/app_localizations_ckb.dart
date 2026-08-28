// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Central Kurdish (`ckb`).
class AppLocalizationsCkb extends AppLocalizations {
  AppLocalizationsCkb([String locale = 'ckb']) : super(locale);

  @override
  String get appName => 'Maqast';

  @override
  String get actionCancel => 'پاشگەزبوونەوە';

  @override
  String get actionDone => 'تەواو';

  @override
  String get actionTryAgain => 'دووبارە هەوڵبدەوە';

  @override
  String get navHome => 'سەرەکی';

  @override
  String get navBookings => 'حیجزەکانم';

  @override
  String get navProfile => 'پرۆفایل';

  @override
  String get loginTagline => 'کورسیەکەت\nچاوەڕێتە.';

  @override
  String get loginSubtitle =>
      'لە چەند چرکەیەکدا لەگەڵ باشترین سەرتاشەکانی شار حیجز بکە. بە هەژماری Google بچۆ ژوورەوە.';

  @override
  String get continueWithGoogle => 'بەردەوامبوون بە Google';

  @override
  String get signingIn => 'چوونەژوورەوە…';

  @override
  String get testLoginButton => 'چوونەژوورەوەی تاقیکاری (گەشەپێدەر)';

  @override
  String get googleSignInFailed =>
      'چوونەژوورەوە بە Google سەرکەوتوو نەبوو. دووبارە هەوڵبدەوە.';

  @override
  String get appleSignInFailed =>
      'چوونەژوورەوە بە Apple سەرکەوتوو نەبوو. دووبارە هەوڵبدەوە.';

  @override
  String get googleSignInHelp =>
      'هەژماری Googleەکەت تەنیا بۆ چوونەژوورەوە بەکاردەهێنین.';

  @override
  String get serverUnreachable =>
      'نەتوانرا پەیوەندی بە ڕاژە بکرێت. پەیوەندیەکەت بپشکنە.';

  @override
  String get browseWithoutAccount => 'تەنها سەیرکردن';

  @override
  String get signInRequiredBody =>
      'هەژمارێک دروست بکە یان بچۆ ژوورەوە بۆ حیجزکردن، نووسینی هەڵسەنگاندن، و شوێنکەوتنی سەردانەکانت.';

  @override
  String get signInAction => 'چوونەژوورەوە';

  @override
  String get signInForBookings => 'بچۆ ژوورەوە بۆ بینینی حیجزەکانت.';

  @override
  String get signInForProfile => 'بچۆ ژوورەوە بۆ ڕێکخستنی هەژمارەکەت.';

  @override
  String get errSlotTaken => 'ئەم کاتە هەر ئێستا گیرا. کاتێکی تر هەڵبژێرە.';

  @override
  String get errOutsideHours => 'ئەم کاتە دەرەوەی کاتەکانی کارکردنە.';

  @override
  String get errBookingNotLive =>
      'ئەم حیجزە ئیتر ناتوانێت داشکاندنی ناساندن بەدەست بهێنێت.';

  @override
  String get errAlreadyCancelled => 'ئەم حیجزە ئیتر ناتوانرێت هەڵوەشێنرێتەوە.';

  @override
  String get errAlreadyDecided => 'ئەم داواکارییە پێشتر چارەسەر کراوە.';

  @override
  String get errNameRejected =>
      'ئەم ناوە ڕێگەپێدراو نییە. تکایە ناوێکی تر هەڵبژێرە.';

  @override
  String get errNameAlreadySet => 'ناوەکەت پێشتر دانراوە.';

  @override
  String get errAlreadyInReferral => 'ئەم حیجزە پێشتر بەشێکە لە ناساندنێک.';

  @override
  String get errNoReferral => 'ئەم حیجزە بەشێک نییە لە ناساندن.';

  @override
  String get errReferralCodeInvalid => 'ئەم کۆدە ئیتر دروست نییە.';

  @override
  String get errReferralSelf => 'ناتوانیت کۆدی خۆت بەکاربهێنیت.';

  @override
  String get errNotABarber => 'تۆ وەک سەرتاش تۆمار نەکراویت.';

  @override
  String get errBadCredentials => 'زانیاری چوونەژوورەوە هەڵەیە.';

  @override
  String get errSessionExpired =>
      'دانیشتنەکە کۆتایی هات. تکایە دووبارە بچۆ ژوورەوە.';

  @override
  String get errBusyRetry => 'ڕاژە سەرقاڵە. تکایە دوای ساتێک هەوڵ بدەرەوە.';

  @override
  String get errGeneric => 'هەڵەیەک ڕوویدا. تکایە دووبارە هەوڵ بدەرەوە.';

  @override
  String homeGreeting1(Object name) {
    return 'بەخێربێیتەوە،\n$name';
  }

  @override
  String homeGreeting2(Object name) {
    return 'ئەمڕۆ شیک دیاریت،\n$name';
  }

  @override
  String homeGreeting3(Object name) {
    return 'ئامادەیت بۆ قژبڕینێکی\nنوێ، $name؟';
  }

  @override
  String homeGreeting4(Object name) {
    return 'خۆشحاڵین بە بینینت،\n$name';
  }

  @override
  String homeGreeting5(Object name) {
    return 'کورسییەکەت چاوەڕێتە،\n$name';
  }

  @override
  String get homeGreetingGuest => 'هاوڕێ';

  @override
  String get searchHint => 'بە ناوی دووکان بگەڕێ…';

  @override
  String get curatedForYou => 'هەڵبژێردراو بۆ تۆ';

  @override
  String get noShopsFound =>
      'هیچ سەرتاشخانەیەک نەدۆزرایەوە. شارێکی تر یان وشەیەکی تر تاقی بکەوە.';

  @override
  String get aboutShop => 'دەربارەی دووکان';

  @override
  String get openingHours => 'کاتی کارکردن';

  @override
  String get closed => 'داخراوە';

  @override
  String get servicesLabel => 'خزمەتگوزاریەکان';

  @override
  String get barbersLabel => 'سەرتاشەکان';

  @override
  String get followUs => 'فۆڵۆومان بکە';

  @override
  String get locationLabel => 'شوێن';

  @override
  String get openInMaps => 'لە نەخشەدا بیکەوە';

  @override
  String get reviewsLabel => 'هەڵسەنگاندنەکان';

  @override
  String get writeReview => 'هەڵسەنگاندنێک بنووسە';

  @override
  String get noReviews =>
      'هێشتا هیچ هەڵسەنگاندنێک نیە — دوای سەردانەکەت یەکەم کەس بە.';

  @override
  String get bookNow => 'ئێستا حیجز بکە';

  @override
  String get featured => 'تایبەت';

  @override
  String get ratingNew => 'نوێ';

  @override
  String get bookAppointment => 'حیجزکردنی کات';

  @override
  String get selectService => 'خزمەتگوزاری هەڵبژێرە';

  @override
  String get selectBarber => 'سەرتاش هەڵبژێرە';

  @override
  String get anyAvailable => 'هەر سەرتاشێکی بەردەست';

  @override
  String get anyBarberSub => 'یەکەم کاتی بەردەست';

  @override
  String get selectDate => 'بەروار هەڵبژێرە';

  @override
  String get selectTime => 'کات هەڵبژێرە';

  @override
  String get noFreeSlots =>
      'هیچ کاتێکی بەردەست نیە لەم ڕۆژە — بەروارێکی تر تاقی بکەوە.';

  @override
  String get pickTime => 'کاتێک هەڵبژێرە';

  @override
  String confirmAt(Object time) {
    return 'پشتڕاستکردنەوە · $time';
  }

  @override
  String get booking => 'حیجز دەکرێت…';

  @override
  String get booked => 'حیجز کرا!';

  @override
  String minutesShort(Object count) {
    return '$count خولەک';
  }

  @override
  String withBarber(Object name) {
    return 'لەگەڵ $name';
  }

  @override
  String get myBookings => 'حیجزەکانم';

  @override
  String get history => 'پێشوو';

  @override
  String get noUpcoming =>
      'هیچ کاتێکی داهاتوو نیە.\nسەرتاشخانەیەک بدۆزەوە و حیجزی داهاتووت بکە.';

  @override
  String get noHistory => 'هێشتا هیچ کاتێکی پێشوو نیە.';

  @override
  String get cancelBooking => 'حیجزەکە هەڵبوەشێنرێتەوە؟';

  @override
  String cancelBookingBody(Object service, Object shop, Object time) {
    return '$service لە $shop، $time.';
  }

  @override
  String get keepIt => 'بیهێڵەوە';

  @override
  String get cancelBookingConfirm => 'هەڵوەشاندنەوەی حیجز';

  @override
  String get statusConfirmed => 'پشتڕاستکراوە';

  @override
  String get statusCompleted => 'تەواوبووە';

  @override
  String get statusCancelled => 'هەڵوەشێنراوەتەوە';

  @override
  String get statusPending => 'چاوەڕوان';

  @override
  String get statusDeclined => 'ڕەتکراوە';

  @override
  String get awaitingApproval => 'چاوەڕێی پەسەندکردنی سەرتاشە';

  @override
  String get notifications => 'ئاگادارکردنەوەکان';

  @override
  String get noNotifications => 'هێشتا هیچ ئاگادارکردنەوەیەک نیە.';

  @override
  String get tabToday => 'ئەمڕۆ';

  @override
  String get tabRequests => 'داواکاریەکان';

  @override
  String get tabStats => 'ئامارەکان';

  @override
  String get tabCustomers => 'کڕیارەکان';

  @override
  String get noAppointmentsToday => 'هیچ کاتێک بۆ ئەمڕۆ نیە.';

  @override
  String get appointmentDone => 'تەواو';

  @override
  String get autoApprove => 'قبووڵکردنی خۆکاری داواکاریەکان';

  @override
  String get autoApproveHint => 'داواکاریە نوێیەکان بە خۆکار پشتڕاست دەکرێن.';

  @override
  String get accept => 'قبووڵکردن';

  @override
  String get decline => 'ڕەتکردنەوە';

  @override
  String get noRequests => 'ئێستا هیچ داواکاریەکی چاوەڕوان نیە.';

  @override
  String visitsCount(Object count) {
    return '$count سەردان';
  }

  @override
  String lastVisit(Object date) {
    return 'دوایین سەردان $date';
  }

  @override
  String get noCustomersYet => 'هێشتا هیچ کڕیارێک نیە.';

  @override
  String get requestDecided => 'تەواو';

  @override
  String get writeReviewTitle => 'هەڵسەنگاندنێک بنووسە';

  @override
  String get reviewGateNote =>
      'هەڵسەنگاندن بۆ ئەو کڕیارانەیە کە سەردانیان تەواوکردووە.';

  @override
  String get reviewHint => 'قژبڕین و خزمەتگوزاری و کەشوهەواکە چۆن بوو؟';

  @override
  String get submitReview => 'ناردنی هەڵسەنگاندن';

  @override
  String get submitting => 'دەنێردرێت…';

  @override
  String get reviewTooShort => 'هەندێک دەربارەی سەردانەکەت بۆ ئەوانیتر بنووسە.';

  @override
  String get profileTitle => 'پرۆفایل';

  @override
  String get sectionSupport => 'پشتگیری';

  @override
  String get sectionAccount => 'هەژمار';

  @override
  String get welcome => 'بەخێربێیت';

  @override
  String get yourName => 'ناوت';

  @override
  String get nameScreenTitle => 'ناوت چییە؟';

  @override
  String get nameScreenBody =>
      'بەم شێوەیە سەرتاشەکان دەتبینن. ناوت تەنها جارێک دادەنرێت و دواتر ناگۆڕدرێت، بۆیە ئەو ناوە هەڵبژێرە کە دەتەوێت بیهێڵیتەوە.';

  @override
  String get nameContinue => 'بەردەوامبوون';

  @override
  String get signOut => 'چوونەدەرەوە';

  @override
  String get signOutQuestion => 'بچیتە دەرەوە؟';

  @override
  String get stay => 'مانەوە';

  @override
  String get deleteAccount => 'سڕینەوەی هەژمار';

  @override
  String get deleteAccountBody =>
      'ئەمە هەژمار و پێشوازی و هەڵسەنگاندنەکانت بۆ هەمیشە دەسڕێتەوە. ناتوانرێت بگەڕێتەوە.';

  @override
  String get deleteAccountConfirm => 'سڕینەوە';

  @override
  String get deleteAccountFailed =>
      'نەتوانرا هەژمارەکەت بسڕدرێتەوە. دووبارە هەوڵبدەوە.';

  @override
  String get privacyPolicy => 'سیاسەتی تایبەتمەندی';

  @override
  String get termsOfService => 'مەرجەکانی خزمەتگوزاری';

  @override
  String get language => 'زمان';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageKurdish => 'کوردی';

  @override
  String get barberDashboard => 'داشبۆردی سەرتاش';

  @override
  String get barberArea => 'سەرتاش';

  @override
  String get openBarberDashboard => 'کردنەوەی داشبۆردی سەرتاش';

  @override
  String workingAt(Object shop) {
    return 'کار دەکات لە $shop';
  }

  @override
  String get totalCuts => 'کۆی قژبڕینەکان';

  @override
  String get totalEarnings => 'کۆی داهات';

  @override
  String get todayBookings => 'ئەمڕۆ';

  @override
  String get upcomingBookings => 'داهاتوو';

  @override
  String get recentCuts => 'دوایین قژبڕینەکان';

  @override
  String get noRecentCuts => 'هێشتا هیچ قژبڕینێک نیە.';

  @override
  String get weekday0 => 'یەکشەممە';

  @override
  String get weekday1 => 'دووشەممە';

  @override
  String get weekday2 => 'سێشەممە';

  @override
  String get weekday3 => 'چوارشەممە';

  @override
  String get weekday4 => 'پێنجشەممە';

  @override
  String get weekday5 => 'هەینی';

  @override
  String get weekday6 => 'شەممە';

  @override
  String get month1 => 'کانوونی دووەم';

  @override
  String get month2 => 'شوبات';

  @override
  String get month3 => 'ئازار';

  @override
  String get month4 => 'نیسان';

  @override
  String get month5 => 'ئایار';

  @override
  String get month6 => 'حوزەیران';

  @override
  String get month7 => 'تەمموز';

  @override
  String get month8 => 'ئاب';

  @override
  String get month9 => 'ئەیلوول';

  @override
  String get month10 => 'تشرینی یەکەم';

  @override
  String get month11 => 'تشرینی دووەم';

  @override
  String get month12 => 'کانوونی یەکەم';

  @override
  String currencyIqd(Object amount) {
    return '$amount د.ع';
  }

  @override
  String get timeAm => 'بەیانی';

  @override
  String get timePm => 'دوای نیوەڕۆ';

  @override
  String get barberOfWeek => 'سەرتاشی هەفتە';

  @override
  String get quickBook => 'حیجزی خێرا';

  @override
  String get quickBookSubtitle => 'نزیکترین دووکانەکان · حیجز بە یەک نەقاندن';

  @override
  String get quickBookTitle => 'حیجزی خێرا';

  @override
  String get quickBookNoShops =>
      'هیچ دووکانێک بەردەست نیە بۆ حیجزی خێرا لە ئێستادا.';

  @override
  String get noShopsInRadius => 'هیچ دووکانێکی سەرتاشی نیە لە ناو ٣ کم لێت.';

  @override
  String get browseAllShops => 'هەموو دووکانەکان ببینە';

  @override
  String get findingNearby => 'گەڕان بۆ دووکانی نزیک لێت…';

  @override
  String get youreBooking => 'تۆ حیجز دەکەیت';

  @override
  String get otherShopsNearby => 'دووکانی تری نزیک';

  @override
  String get recommendedBadge => 'پێشنیارکراو';

  @override
  String get book => 'حیجز بکە';

  @override
  String get customize => 'کڕیارخوازکردن';

  @override
  String get quickBookHint => 'سەرتاشەکە داواکارییەکەت پەسەند دەکات.';

  @override
  String get locationOffBanner =>
      'شوێن ناچالاکە — باشترین دووکانەکان پیشان دەدرێن لە جیاتی نزیکترینەکان.';

  @override
  String get useMyLocation => 'شوێنی من بەکاربهێنە';

  @override
  String distanceKm(Object km) {
    return '$km کم';
  }

  @override
  String distanceM(Object m) {
    return '$m م';
  }

  @override
  String get dayToday => 'ئەمڕۆ';

  @override
  String get dayTomorrow => 'بەیانی';

  @override
  String get dayAfterTomorrow => 'دووسبەی';

  @override
  String get nextUp => 'دواتر';

  @override
  String get startingNow => 'ئێستا';

  @override
  String get inProgressLabel => 'لە بەردەوامبووندایە';

  @override
  String startsInMin(Object count) {
    return 'دوای $count خولەک';
  }

  @override
  String startsInHours(Object count) {
    return 'دوای $count کاتژمێر';
  }

  @override
  String startsInDays(Object count) {
    return 'دوای $count ڕۆژ';
  }

  @override
  String get nothingLeftToday => 'هیچ کاتێک نەماوە بۆ ئەمڕۆ';

  @override
  String get declineQuestion => 'ئەم داواکارییە ڕەت بکرێتەوە؟';

  @override
  String declineBody(Object customer, Object service) {
    return 'بە $customer ڕادەگەیەنرێت کە حیجزی $service پەسەند نەکرا.';
  }

  @override
  String get expectedToday => 'چاوەڕوانکراو ئەمڕۆ';

  @override
  String get reservationsLabel => 'حیجزەکان';

  @override
  String nDone(Object count) {
    return '$count تەواوبوو';
  }

  @override
  String get allClearToday => 'هیچ کاتێک نەماوە';

  @override
  String get ifAllAccepted => 'ئەگەر هەموو پەسەندکرا';

  @override
  String get newRequests => 'داواکاری نوێ';

  @override
  String get todaysReservations => 'حیجزەکانی ئەمڕۆ';

  @override
  String get avgPerCut => 'تێکڕا بۆ هەر قژبڕین';

  @override
  String get pendingRequests => 'داواکاری چاوەڕوان';

  @override
  String get requestAccepted => 'داواکاری پەسەندکرا';

  @override
  String get requestDeclined => 'داواکاری ڕەتکرایەوە';

  @override
  String get bringAFriend => 'هاوڕێیەک بهێنە';

  @override
  String bringAFriendOffer(Object amount) {
    return 'تۆ و هاوڕێکەت هەریەکە $amount داشکاندن وەردەگرن';
  }

  @override
  String get bringAFriendHow =>
      'کۆدەکەت هاوبەش بکە، پێکەوە حجز بکەن، پاشان هەردووکتان کۆدی سەرتاشەکە سکان بکەن.';

  @override
  String get yourInviteCode => 'کۆدی بانگهێشتنەکەت';

  @override
  String get shareCode => 'هاوبەشکردنی کۆد';

  @override
  String get codeCopied => 'کۆد کۆپی کرا';

  @override
  String get haveACode => 'کۆدی هاوڕێیەکت هەیە؟';

  @override
  String get enterCode => 'کۆد بنووسە';

  @override
  String get joinWithCode => 'کۆد بەکاربهێنە';

  @override
  String get friendJoined => 'هاوڕێکەت بەشدار بوو';

  @override
  String get waitingForFriend => 'چاوەڕوانی هاوڕێیەک بۆ بەکارهێنانی کۆدەکەت';

  @override
  String get scanAtShop => 'لە شوێنەکە سکان بکە';

  @override
  String get scanBarberCode => 'کۆدی سەرتاشەکە سکان بکە';

  @override
  String get youScanned => 'تۆ سکانت کرد';

  @override
  String get friendScannedYet => 'چاوەڕوانی سکانی هاوڕێکەت';

  @override
  String get discountApplied => 'داشکاندن جێبەجێ کرا';

  @override
  String discountEarned(Object amount) {
    return 'هەریەکەتان $amount داشکاندنتان وەرگرت';
  }

  @override
  String get referralVoided => 'ئەم پێشکەشکراوە چیتر بەردەست نییە';

  @override
  String get showThisCode => 'ئەمە پیشانی کڕیارەکانت بدە';

  @override
  String get referralCheckIn => 'تۆمارکردنی هاوڕێ هێنان';

  @override
  String get qrRefreshes => 'ئەم کۆدە بەخۆکارانە نوێ دەبێتەوە';

  @override
  String bothMustScan(Object amount) {
    return 'هەردوو هاوڕێ ئەم کۆدە سکان دەکەن بۆ $amount داشکاندن بۆ هەریەکە';
  }

  @override
  String get youPay => 'دەدەیت';

  @override
  String wasPrice(Object amount) {
    return 'پێشتر $amount';
  }

  @override
  String get bookForTwo => 'بۆ دوو کەس حیجز بکە';

  @override
  String bookForTwoSub(Object amount) {
    return 'تۆ و هاوڕێکەت، هەریەکە $amount داشکاندن';
  }

  @override
  String get yourCut => 'قژبڕینی خۆت';

  @override
  String get friendsCut => 'قژبڕینی هاوڕێکەت';

  @override
  String get friendsName => 'ناوی هاوڕێ (ئارەزوومەندانە)';

  @override
  String get friendsNameHint => 'وەک: کاروان';

  @override
  String doubleSummary(Object total, Object saved) {
    return '٢ قژبڕین · $total · $saved پاشەکەوت';
  }

  @override
  String confirmDouble(Object total) {
    return 'هەردووکیان حیجز بکە · $total';
  }

  @override
  String get doubleBooked => 'بۆ دوو کەس حیجز کرا!';

  @override
  String get doubleBadge => 'دووانە';

  @override
  String get pickTwoServices => 'بۆ هەریەکەتان خزمەتگوزاریەک هەڵبژێرە';

  @override
  String get friendDeal => 'هاوڕێیەک بهێنە';

  @override
  String amountOff(Object amount) {
    return '$amount داشکاندن';
  }

  @override
  String get limitedDeal => 'داشکاندنی کاتی';

  @override
  String bookForTwoBanner(Object amount) {
    return 'بۆ دوو کەس حیجز بکە و هەریەکە $amount پاشەکەوت بکە';
  }

  @override
  String appVersion(Object version) {
    return 'وەشان $version';
  }

  @override
  String get doubleDealLabel => 'داشکاندنی هاوڕێ هێنان';

  @override
  String get yourCutLabel => 'تۆ';

  @override
  String get totalForTwo => 'کۆی گشتی بۆ دوو کەس';

  @override
  String get onboardingSkip => 'بازیبدە';

  @override
  String get onboardingNext => 'دواتر';

  @override
  String get onboardingStart => 'دەستپێبکە';

  @override
  String get replayTour => 'دووبارە پیشاندانی ڕێنمایی';

  @override
  String get obCustomer1Title => 'سەرتاشخانەکەت بدۆزەوە';

  @override
  String get obCustomer1Body =>
      'لە شاردا بگەڕێ یان با نزیکترین شوێنەکانت بۆ هەڵبژێرین.';

  @override
  String get obCustomer2Title => 'لە چەند چرکەیەکدا حیجز بکە';

  @override
  String get obCustomer2Body =>
      'خزمەتگوزاری و سەرتاش و کات هەڵبژێرە. سەرتاشەکە پشتڕاستی دەکاتەوە.';

  @override
  String get obCustomer3Title => 'هاوڕێیەک بهێنە، هەردووکتان پاشەکەوت بکەن';

  @override
  String get obCustomer3Body =>
      'لە شوێنە بەشداربووەکاندا دوو قژبڕین پێکەوە حیجز بکەن و هەریەکەتان داشکاندن وەردەگرن.';

  @override
  String get obCustomer4Title => 'هیچ کاتێک لەدەست مەدە';

  @override
  String get obCustomer4Body =>
      'هەموو حیجزەکانت لە یەک شوێندان، و پێش کاتەکەت بیرت دەخەینەوە.';

  @override
  String get obBarber1Title => 'داواکاریەکانت';

  @override
  String get obBarber1Body =>
      'داواکاریە نوێیەکان لێرە دێن. بە یەک نەقاندن قبووڵ یان ڕەتیان بکەرەوە.';

  @override
  String get obBarber2Title => 'ڕۆژەکەت لەبەرچاو';

  @override
  String get obBarber2Body =>
      'کاتەکانی ئەمڕۆ بە ڕیزبەندی ببینە، یان قبووڵکردنی خۆکار چالاک بکە.';

  @override
  String get obBarber3Title => 'کارەکەت بناسە';

  @override
  String get obBarber3Body =>
      'قژبڕین و داهات و ئەو کڕیارانە بەدواداچوون بکە کە دێنەوە.';
}
