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
  String get browseWithoutAccount => 'Just looking around';

  @override
  String get signInRequiredBody =>
      'Create an account or sign in to book appointments, leave reviews, and keep track of your visits.';

  @override
  String get signInAction => 'SIGN IN';

  @override
  String get signInForBookings => 'Sign in to see your bookings.';

  @override
  String get signInForProfile => 'Sign in to manage your account.';

  @override
  String get errSlotTaken => 'That time was just taken. Pick another slot.';

  @override
  String get errOutsideHours => 'That time is outside opening hours.';

  @override
  String get errBookingNotLive =>
      'This booking can no longer earn a referral discount.';

  @override
  String get errAlreadyCancelled =>
      'This reservation can no longer be cancelled.';

  @override
  String get errAlreadyDecided => 'This request was already handled.';

  @override
  String get errNameRejected =>
      'This name isn\'t allowed. Please choose another.';

  @override
  String get errNameAlreadySet => 'Your name has already been set.';

  @override
  String get errAlreadyInReferral =>
      'This booking is already part of a referral.';

  @override
  String get errNoReferral => 'This booking is not part of a referral.';

  @override
  String get errReferralCodeInvalid => 'That code is no longer valid.';

  @override
  String get errReferralSelf => 'You can\'t use your own code.';

  @override
  String get errNotABarber => 'You\'re not registered as a barber.';

  @override
  String get errBadCredentials => 'Invalid credentials.';

  @override
  String get errSessionExpired => 'Session expired. Please sign in again.';

  @override
  String get errBusyRetry =>
      'The service is busy. Please try again in a moment.';

  @override
  String get errGeneric => 'Something went wrong. Please try again.';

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
  String get sectionSupport => 'Support';

  @override
  String get sectionAccount => 'Account';

  @override
  String get welcome => 'Welcome';

  @override
  String get yourName => 'Your name';

  @override
  String get nameScreenTitle => 'What\'s your name?';

  @override
  String get nameScreenBody =>
      'This is how barbers will see you. Your name is set once and can\'t be changed later, so pick the one you want to keep.';

  @override
  String get nameContinue => 'CONTINUE';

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
  String get month1 => 'January';

  @override
  String get month2 => 'February';

  @override
  String get month3 => 'March';

  @override
  String get month4 => 'April';

  @override
  String get month5 => 'May';

  @override
  String get month6 => 'June';

  @override
  String get month7 => 'July';

  @override
  String get month8 => 'August';

  @override
  String get month9 => 'September';

  @override
  String get month10 => 'October';

  @override
  String get month11 => 'November';

  @override
  String get month12 => 'December';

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

  @override
  String get nextUp => 'Next up';

  @override
  String get startingNow => 'Now';

  @override
  String get inProgressLabel => 'In progress';

  @override
  String startsInMin(Object count) {
    return 'in $count min';
  }

  @override
  String startsInHours(Object count) {
    return 'in $count h';
  }

  @override
  String startsInDays(Object count) {
    return 'in $count d';
  }

  @override
  String get nothingLeftToday => 'Nothing left today';

  @override
  String get declineQuestion => 'Decline this request?';

  @override
  String declineBody(Object customer, Object service) {
    return '$customer will be told their $service booking wasn\'t accepted.';
  }

  @override
  String get expectedToday => 'Expected today';

  @override
  String get reservationsLabel => 'Reservations';

  @override
  String nDone(Object count) {
    return '$count done';
  }

  @override
  String get allClearToday => 'All caught up';

  @override
  String get ifAllAccepted => 'if all accepted';

  @override
  String get newRequests => 'New requests';

  @override
  String get todaysReservations => 'Today\'s reservations';

  @override
  String get avgPerCut => 'Avg / cut';

  @override
  String get pendingRequests => 'Pending requests';

  @override
  String get requestAccepted => 'Request accepted';

  @override
  String get requestDeclined => 'Request declined';

  @override
  String get bringAFriend => 'Bring a friend';

  @override
  String bringAFriendOffer(Object amount) {
    return 'You and a friend each get $amount off';
  }

  @override
  String get bringAFriendHow =>
      'Share your code, book together, then both scan the barber\'s code at the shop.';

  @override
  String get yourInviteCode => 'Your invite code';

  @override
  String get shareCode => 'Share code';

  @override
  String get codeCopied => 'Code copied';

  @override
  String get haveACode => 'Have a friend\'s code?';

  @override
  String get enterCode => 'Enter code';

  @override
  String get joinWithCode => 'Use code';

  @override
  String get friendJoined => 'Your friend joined';

  @override
  String get waitingForFriend => 'Waiting for a friend to use your code';

  @override
  String get scanAtShop => 'Scan at the shop';

  @override
  String get scanBarberCode => 'Scan the barber\'s code';

  @override
  String get youScanned => 'You\'ve scanned';

  @override
  String get friendScannedYet => 'Waiting for your friend to scan';

  @override
  String get discountApplied => 'Discount applied';

  @override
  String discountEarned(Object amount) {
    return 'You each got $amount off';
  }

  @override
  String get referralVoided => 'This offer is no longer available';

  @override
  String get showThisCode => 'Show this to your customers';

  @override
  String get referralCheckIn => 'Bring-a-friend check-in';

  @override
  String get qrRefreshes => 'This code refreshes automatically';

  @override
  String bothMustScan(Object amount) {
    return 'Both friends scan this code to get $amount off each';
  }

  @override
  String get youPay => 'You pay';

  @override
  String wasPrice(Object amount) {
    return 'was $amount';
  }

  @override
  String get bookForTwo => 'Book for two';

  @override
  String bookForTwoSub(Object amount) {
    return 'You and a friend, $amount off each';
  }

  @override
  String get yourCut => 'Your cut';

  @override
  String get friendsCut => 'Friend\'s cut';

  @override
  String get friendsName => 'Friend\'s name (optional)';

  @override
  String get friendsNameHint => 'e.g. Karwan';

  @override
  String doubleSummary(Object total, Object saved) {
    return '2 cuts · $total · save $saved';
  }

  @override
  String confirmDouble(Object total) {
    return 'Book both · $total';
  }

  @override
  String get doubleBooked => 'Booked for two!';

  @override
  String get doubleBadge => 'DOUBLE';

  @override
  String get pickTwoServices => 'Pick a service for each of you';

  @override
  String get friendDeal => 'BRING A FRIEND';

  @override
  String amountOff(Object amount) {
    return '$amount OFF';
  }

  @override
  String get limitedDeal => 'LIMITED DEAL';

  @override
  String bookForTwoBanner(Object amount) {
    return 'Book for two and you each save $amount';
  }

  @override
  String appVersion(Object version) {
    return 'Version $version';
  }

  @override
  String get doubleDealLabel => 'BRING-A-FRIEND DEAL';

  @override
  String get yourCutLabel => 'You';

  @override
  String get totalForTwo => 'Total for two';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingStart => 'Get started';

  @override
  String get replayTour => 'Replay the tour';

  @override
  String get obCustomer1Title => 'Find your barbershop';

  @override
  String get obCustomer1Body =>
      'Search the city or let us pick the nearest shops to you.';

  @override
  String get obCustomer2Title => 'Book in seconds';

  @override
  String get obCustomer2Body =>
      'Pick a service, a barber and a time. The barber confirms it.';

  @override
  String get obCustomer3Title => 'Bring a friend, both save';

  @override
  String get obCustomer3Body =>
      'Book two cuts together at taking-part shops and you each get money off.';

  @override
  String get obCustomer4Title => 'Never miss a cut';

  @override
  String get obCustomer4Body =>
      'Your bookings live in one place, and we remind you before you\'re due.';

  @override
  String get obBarber1Title => 'Your requests';

  @override
  String get obBarber1Body =>
      'New booking requests land here. Accept or decline in one tap.';

  @override
  String get obBarber2Title => 'Your day at a glance';

  @override
  String get obBarber2Body =>
      'See today\'s appointments in order, or switch on auto-approve to confirm them for you.';

  @override
  String get obBarber3Title => 'Know your business';

  @override
  String get obBarber3Body =>
      'Track your cuts, your earnings and the customers who keep coming back.';
}
