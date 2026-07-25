// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Maqast';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionSave => 'Save';

  @override
  String get actionDone => 'DONE';

  @override
  String get actionTryAgain => 'TRY AGAIN';

  @override
  String get navHome => 'Home';

  @override
  String get navBookings => 'Bookings';

  @override
  String get navProfile => 'Profile';

  @override
  String get loginTagline => 'Your chair is\nwaiting.';

  @override
  String get loginSubtitle =>
      'Book master barbers across the city in seconds. Sign in with your Google account.';

  @override
  String get continueWithGoogle => 'CONTINUE WITH GOOGLE';

  @override
  String get signingIn => 'SIGNING IN…';

  @override
  String get testLoginButton => 'TEST LOGIN (DEV)';

  @override
  String get googleSignInFailed => 'Google sign-in failed. Try again.';

  @override
  String get appleSignInFailed => 'Apple sign-in failed. Try again.';

  @override
  String get googleSignInHelp =>
      'We only use your Google account to sign you in.';

  @override
  String get serverUnreachable =>
      'Could not reach the server. Check your connection.';

  @override
  String homeGreeting1(Object name) {
    return 'Welcome back,\n$name';
  }

  @override
  String homeGreeting2(Object name) {
    return 'Looking sharp today,\n$name';
  }

  @override
  String homeGreeting3(Object name) {
    return 'Ready for a fresh\ncut, $name?';
  }

  @override
  String homeGreeting4(Object name) {
    return 'Good to see you,\n$name';
  }

  @override
  String homeGreeting5(Object name) {
    return 'Your chair awaits,\n$name';
  }

  @override
  String get homeGreetingGuest => 'friend';

  @override
  String get searchHint => 'Search by shop name…';

  @override
  String get allCities => 'All cities';

  @override
  String get curatedForYou => 'CURATED FOR YOU';

  @override
  String get noShopsFound =>
      'No barbershops match. Try another city or search term.';

  @override
  String get aboutShop => 'ABOUT THE SHOP';

  @override
  String get openingHours => 'OPENING HOURS';

  @override
  String get closed => 'Closed';

  @override
  String get servicesLabel => 'SERVICES';

  @override
  String get barbersLabel => 'BARBERS';

  @override
  String get followUs => 'FOLLOW US';

  @override
  String get locationLabel => 'LOCATION';

  @override
  String get openInMaps => 'Open in Maps';

  @override
  String get reviewsLabel => 'REVIEWS';

  @override
  String get writeReview => 'Write a review';

  @override
  String get noReviews => 'No reviews yet — be the first after your visit.';

  @override
  String get bookNow => 'BOOK NOW';

  @override
  String get featured => 'FEATURED';

  @override
  String get ratingNew => 'New';

  @override
  String get bookAppointment => 'BOOK APPOINTMENT';

  @override
  String get selectService => 'SELECT SERVICE';

  @override
  String get selectBarber => 'SELECT BARBER';

  @override
  String get anyAvailable => 'Any available';

  @override
  String get anyBarberSub => 'First open slot';

  @override
  String get selectDate => 'SELECT DATE';

  @override
  String get selectTime => 'SELECT TIME';

  @override
  String get noFreeSlots => 'No free slots this day — try another date.';

  @override
  String get pickTime => 'PICK A TIME';

  @override
  String confirmAt(Object time) {
    return 'CONFIRM · $time';
  }

  @override
  String get booking => 'BOOKING…';

  @override
  String get booked => 'Booked!';

  @override
  String minutesShort(Object count) {
    return '$count min';
  }

  @override
  String withBarber(Object name) {
    return 'with $name';
  }

  @override
  String get myBookings => 'MY BOOKINGS';

  @override
  String get upcoming => 'Upcoming';

  @override
  String get history => 'History';

  @override
  String get noUpcoming =>
      'No upcoming appointments.\nFind a barbershop and book your next cut.';

  @override
  String get noHistory => 'No past appointments yet.';

  @override
  String get cancelBooking => 'Cancel booking?';

  @override
  String cancelBookingBody(Object service, Object shop, Object time) {
    return '$service at $shop, $time.';
  }

  @override
  String get keepIt => 'Keep it';

  @override
  String get cancelBookingConfirm => 'Cancel booking';

  @override
  String get statusConfirmed => 'CONFIRMED';

  @override
  String get statusCompleted => 'COMPLETED';

  @override
  String get statusCancelled => 'CANCELLED';

  @override
  String get statusPending => 'PENDING';

  @override
  String get statusDeclined => 'DECLINED';

  @override
  String get awaitingApproval => 'Awaiting the barber\'s approval';

  @override
  String get notifications => 'NOTIFICATIONS';

  @override
  String get noNotifications => 'No notifications yet.';

  @override
  String get tabToday => 'Today';

  @override
  String get tabRequests => 'Requests';

  @override
  String get tabStats => 'Stats';

  @override
  String get tabCustomers => 'Customers';

  @override
  String get noAppointmentsToday => 'No appointments today.';

  @override
  String get appointmentDone => 'Done';

  @override
  String get autoApprove => 'Auto-approve requests';

  @override
  String get autoApproveHint =>
      'New booking requests are confirmed automatically.';

  @override
  String get accept => 'ACCEPT';

  @override
  String get decline => 'DECLINE';

  @override
  String get noRequests => 'No pending requests right now.';

  @override
  String visitsCount(Object count) {
    return '$count visits';
  }

  @override
  String lastVisit(Object date) {
    return 'Last visit $date';
  }

  @override
  String get noCustomersYet => 'No customers yet.';

  @override
  String get requestDecided => 'Done';

  @override
  String get writeReviewTitle => 'WRITE A REVIEW';

  @override
  String get reviewGateNote =>
      'Reviews are open to customers with a completed visit.';

  @override
  String get reviewHint => 'How was the cut, the service, the atmosphere?';

  @override
  String get submitReview => 'SUBMIT REVIEW';

  @override
  String get submitting => 'SUBMITTING…';

  @override
  String get reviewTooShort => 'Tell others a little about your visit.';

  @override
  String get profileTitle => 'PROFILE';

  @override
  String get welcome => 'Welcome';

  @override
  String get editName => 'EDIT NAME';

  @override
  String get yourName => 'Your name';

  @override
  String get signOut => 'SIGN OUT';

  @override
  String get signOutQuestion => 'Sign out?';

  @override
  String get stay => 'Stay';

  @override
  String get deleteAccount => 'DELETE ACCOUNT';

  @override
  String get deleteAccountBody =>
      'This permanently deletes your account, bookings, and reviews. This can\'t be undone.';

  @override
  String get deleteAccountConfirm => 'Delete';

  @override
  String get deleteAccountFailed => 'Could not delete your account. Try again.';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get language => 'LANGUAGE';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageKurdish => 'کوردی';

  @override
  String get barberDashboard => 'BARBER DASHBOARD';

  @override
  String get barberArea => 'BARBER';

  @override
  String get openBarberDashboard => 'Open barber dashboard';

  @override
  String workingAt(Object shop) {
    return 'Working at $shop';
  }

  @override
  String get totalCuts => 'Total cuts';

  @override
  String get totalEarnings => 'Total earnings';

  @override
  String get todayBookings => 'Today';

  @override
  String get upcomingBookings => 'Upcoming';

  @override
  String get recentCuts => 'RECENT CUTS';

  @override
  String get noRecentCuts => 'No cuts yet.';

  @override
  String get weekday0 => 'Sunday';

  @override
  String get weekday1 => 'Monday';

  @override
  String get weekday2 => 'Tuesday';

  @override
  String get weekday3 => 'Wednesday';

  @override
  String get weekday4 => 'Thursday';

  @override
  String get weekday5 => 'Friday';

  @override
  String get weekday6 => 'Saturday';

  @override
  String currencyIqd(Object amount) {
    return '$amount IQD';
  }

  @override
  String get timeAm => 'AM';

  @override
  String get timePm => 'PM';

  @override
  String get barberOfWeek => 'Barber of the Week';

  @override
  String get quickBook => 'Quick booking';

  @override
  String get quickBookSubtitle => 'Nearest shops · one-tap booking';

  @override
  String get quickBookTitle => 'QUICK BOOKING';

  @override
  String get quickBookNoShops =>
      'No shops available for quick booking right now.';

  @override
  String get noShopsInRadius => 'No barbershops within 3 km of you.';

  @override
  String get browseAllShops => 'BROWSE ALL SHOPS';

  @override
  String get findingNearby => 'Finding shops near you…';

  @override
  String get youreBooking => 'YOU\'RE BOOKING';

  @override
  String get otherShopsNearby => 'OTHER SHOPS NEARBY';

  @override
  String get recommendedBadge => 'RECOMMENDED';

  @override
  String get book => 'BOOK';

  @override
  String get customize => 'Customize';

  @override
  String get quickBookHint => 'The barber confirms your request.';

  @override
  String get locationOffBanner =>
      'Location is off — showing top shops instead of the nearest.';

  @override
  String get useMyLocation => 'USE MY LOCATION';

  @override
  String distanceKm(Object km) {
    return '$km km';
  }

  @override
  String distanceM(Object m) {
    return '$m m';
  }

  @override
  String get dayToday => 'Today';

  @override
  String get dayTomorrow => 'Tomorrow';

  @override
  String get dayAfterTomorrow => 'After tomorrow';
}
