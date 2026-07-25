import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_ckb.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('ckb'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Maqast'**
  String get appName;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionDone.
  ///
  /// In en, this message translates to:
  /// **'DONE'**
  String get actionDone;

  /// No description provided for @actionTryAgain.
  ///
  /// In en, this message translates to:
  /// **'TRY AGAIN'**
  String get actionTryAgain;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navBookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get navBookings;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @loginTagline.
  ///
  /// In en, this message translates to:
  /// **'Your chair is\nwaiting.'**
  String get loginTagline;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Book master barbers across the city in seconds. Sign in with your Google account.'**
  String get loginSubtitle;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'CONTINUE WITH GOOGLE'**
  String get continueWithGoogle;

  /// No description provided for @signingIn.
  ///
  /// In en, this message translates to:
  /// **'SIGNING IN…'**
  String get signingIn;

  /// No description provided for @testLoginButton.
  ///
  /// In en, this message translates to:
  /// **'TEST LOGIN (DEV)'**
  String get testLoginButton;

  /// No description provided for @googleSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in failed. Try again.'**
  String get googleSignInFailed;

  /// No description provided for @appleSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Apple sign-in failed. Try again.'**
  String get appleSignInFailed;

  /// No description provided for @googleSignInHelp.
  ///
  /// In en, this message translates to:
  /// **'We only use your Google account to sign you in.'**
  String get googleSignInHelp;

  /// No description provided for @serverUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check your connection.'**
  String get serverUnreachable;

  /// No description provided for @homeGreeting1.
  ///
  /// In en, this message translates to:
  /// **'Welcome back,\n{name}'**
  String homeGreeting1(Object name);

  /// No description provided for @homeGreeting2.
  ///
  /// In en, this message translates to:
  /// **'Looking sharp today,\n{name}'**
  String homeGreeting2(Object name);

  /// No description provided for @homeGreeting3.
  ///
  /// In en, this message translates to:
  /// **'Ready for a fresh\ncut, {name}?'**
  String homeGreeting3(Object name);

  /// No description provided for @homeGreeting4.
  ///
  /// In en, this message translates to:
  /// **'Good to see you,\n{name}'**
  String homeGreeting4(Object name);

  /// No description provided for @homeGreeting5.
  ///
  /// In en, this message translates to:
  /// **'Your chair awaits,\n{name}'**
  String homeGreeting5(Object name);

  /// No description provided for @homeGreetingGuest.
  ///
  /// In en, this message translates to:
  /// **'friend'**
  String get homeGreetingGuest;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by shop name…'**
  String get searchHint;

  /// No description provided for @allCities.
  ///
  /// In en, this message translates to:
  /// **'All cities'**
  String get allCities;

  /// No description provided for @curatedForYou.
  ///
  /// In en, this message translates to:
  /// **'CURATED FOR YOU'**
  String get curatedForYou;

  /// No description provided for @noShopsFound.
  ///
  /// In en, this message translates to:
  /// **'No barbershops match. Try another city or search term.'**
  String get noShopsFound;

  /// No description provided for @aboutShop.
  ///
  /// In en, this message translates to:
  /// **'ABOUT THE SHOP'**
  String get aboutShop;

  /// No description provided for @openingHours.
  ///
  /// In en, this message translates to:
  /// **'OPENING HOURS'**
  String get openingHours;

  /// No description provided for @closed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closed;

  /// No description provided for @servicesLabel.
  ///
  /// In en, this message translates to:
  /// **'SERVICES'**
  String get servicesLabel;

  /// No description provided for @barbersLabel.
  ///
  /// In en, this message translates to:
  /// **'BARBERS'**
  String get barbersLabel;

  /// No description provided for @followUs.
  ///
  /// In en, this message translates to:
  /// **'FOLLOW US'**
  String get followUs;

  /// No description provided for @locationLabel.
  ///
  /// In en, this message translates to:
  /// **'LOCATION'**
  String get locationLabel;

  /// No description provided for @openInMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Maps'**
  String get openInMaps;

  /// No description provided for @reviewsLabel.
  ///
  /// In en, this message translates to:
  /// **'REVIEWS'**
  String get reviewsLabel;

  /// No description provided for @writeReview.
  ///
  /// In en, this message translates to:
  /// **'Write a review'**
  String get writeReview;

  /// No description provided for @noReviews.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet — be the first after your visit.'**
  String get noReviews;

  /// No description provided for @bookNow.
  ///
  /// In en, this message translates to:
  /// **'BOOK NOW'**
  String get bookNow;

  /// No description provided for @featured.
  ///
  /// In en, this message translates to:
  /// **'FEATURED'**
  String get featured;

  /// No description provided for @ratingNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get ratingNew;

  /// No description provided for @bookAppointment.
  ///
  /// In en, this message translates to:
  /// **'BOOK APPOINTMENT'**
  String get bookAppointment;

  /// No description provided for @selectService.
  ///
  /// In en, this message translates to:
  /// **'SELECT SERVICE'**
  String get selectService;

  /// No description provided for @selectBarber.
  ///
  /// In en, this message translates to:
  /// **'SELECT BARBER'**
  String get selectBarber;

  /// No description provided for @anyAvailable.
  ///
  /// In en, this message translates to:
  /// **'Any available'**
  String get anyAvailable;

  /// No description provided for @anyBarberSub.
  ///
  /// In en, this message translates to:
  /// **'First open slot'**
  String get anyBarberSub;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'SELECT DATE'**
  String get selectDate;

  /// No description provided for @selectTime.
  ///
  /// In en, this message translates to:
  /// **'SELECT TIME'**
  String get selectTime;

  /// No description provided for @noFreeSlots.
  ///
  /// In en, this message translates to:
  /// **'No free slots this day — try another date.'**
  String get noFreeSlots;

  /// No description provided for @pickTime.
  ///
  /// In en, this message translates to:
  /// **'PICK A TIME'**
  String get pickTime;

  /// No description provided for @confirmAt.
  ///
  /// In en, this message translates to:
  /// **'CONFIRM · {time}'**
  String confirmAt(Object time);

  /// No description provided for @booking.
  ///
  /// In en, this message translates to:
  /// **'BOOKING…'**
  String get booking;

  /// No description provided for @booked.
  ///
  /// In en, this message translates to:
  /// **'Booked!'**
  String get booked;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String minutesShort(Object count);

  /// No description provided for @withBarber.
  ///
  /// In en, this message translates to:
  /// **'with {name}'**
  String withBarber(Object name);

  /// No description provided for @myBookings.
  ///
  /// In en, this message translates to:
  /// **'MY BOOKINGS'**
  String get myBookings;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @noUpcoming.
  ///
  /// In en, this message translates to:
  /// **'No upcoming appointments.\nFind a barbershop and book your next cut.'**
  String get noUpcoming;

  /// No description provided for @noHistory.
  ///
  /// In en, this message translates to:
  /// **'No past appointments yet.'**
  String get noHistory;

  /// No description provided for @cancelBooking.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking?'**
  String get cancelBooking;

  /// No description provided for @cancelBookingBody.
  ///
  /// In en, this message translates to:
  /// **'{service} at {shop}, {time}.'**
  String cancelBookingBody(Object service, Object shop, Object time);

  /// No description provided for @keepIt.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get keepIt;

  /// No description provided for @cancelBookingConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get cancelBookingConfirm;

  /// No description provided for @statusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'CONFIRMED'**
  String get statusConfirmed;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'COMPLETED'**
  String get statusCompleted;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'CANCELLED'**
  String get statusCancelled;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'PENDING'**
  String get statusPending;

  /// No description provided for @statusDeclined.
  ///
  /// In en, this message translates to:
  /// **'DECLINED'**
  String get statusDeclined;

  /// No description provided for @awaitingApproval.
  ///
  /// In en, this message translates to:
  /// **'Awaiting the barber\'s approval'**
  String get awaitingApproval;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'NOTIFICATIONS'**
  String get notifications;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet.'**
  String get noNotifications;

  /// No description provided for @tabToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tabToday;

  /// No description provided for @tabRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get tabRequests;

  /// No description provided for @tabStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get tabStats;

  /// No description provided for @tabCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get tabCustomers;

  /// No description provided for @noAppointmentsToday.
  ///
  /// In en, this message translates to:
  /// **'No appointments today.'**
  String get noAppointmentsToday;

  /// No description provided for @appointmentDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get appointmentDone;

  /// No description provided for @autoApprove.
  ///
  /// In en, this message translates to:
  /// **'Auto-approve requests'**
  String get autoApprove;

  /// No description provided for @autoApproveHint.
  ///
  /// In en, this message translates to:
  /// **'New booking requests are confirmed automatically.'**
  String get autoApproveHint;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'ACCEPT'**
  String get accept;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'DECLINE'**
  String get decline;

  /// No description provided for @noRequests.
  ///
  /// In en, this message translates to:
  /// **'No pending requests right now.'**
  String get noRequests;

  /// No description provided for @visitsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} visits'**
  String visitsCount(Object count);

  /// No description provided for @lastVisit.
  ///
  /// In en, this message translates to:
  /// **'Last visit {date}'**
  String lastVisit(Object date);

  /// No description provided for @noCustomersYet.
  ///
  /// In en, this message translates to:
  /// **'No customers yet.'**
  String get noCustomersYet;

  /// No description provided for @requestDecided.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get requestDecided;

  /// No description provided for @writeReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'WRITE A REVIEW'**
  String get writeReviewTitle;

  /// No description provided for @reviewGateNote.
  ///
  /// In en, this message translates to:
  /// **'Reviews are open to customers with a completed visit.'**
  String get reviewGateNote;

  /// No description provided for @reviewHint.
  ///
  /// In en, this message translates to:
  /// **'How was the cut, the service, the atmosphere?'**
  String get reviewHint;

  /// No description provided for @submitReview.
  ///
  /// In en, this message translates to:
  /// **'SUBMIT REVIEW'**
  String get submitReview;

  /// No description provided for @submitting.
  ///
  /// In en, this message translates to:
  /// **'SUBMITTING…'**
  String get submitting;

  /// No description provided for @reviewTooShort.
  ///
  /// In en, this message translates to:
  /// **'Tell others a little about your visit.'**
  String get reviewTooShort;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'PROFILE'**
  String get profileTitle;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @editName.
  ///
  /// In en, this message translates to:
  /// **'EDIT NAME'**
  String get editName;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'SIGN OUT'**
  String get signOut;

  /// No description provided for @signOutQuestion.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutQuestion;

  /// No description provided for @stay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get stay;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'DELETE ACCOUNT'**
  String get deleteAccount;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account, bookings, and reviews. This can\'t be undone.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAccountConfirm;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete your account. Try again.'**
  String get deleteAccountFailed;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'LANGUAGE'**
  String get language;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languageKurdish.
  ///
  /// In en, this message translates to:
  /// **'کوردی'**
  String get languageKurdish;

  /// No description provided for @barberDashboard.
  ///
  /// In en, this message translates to:
  /// **'BARBER DASHBOARD'**
  String get barberDashboard;

  /// No description provided for @barberArea.
  ///
  /// In en, this message translates to:
  /// **'BARBER'**
  String get barberArea;

  /// No description provided for @openBarberDashboard.
  ///
  /// In en, this message translates to:
  /// **'Open barber dashboard'**
  String get openBarberDashboard;

  /// No description provided for @workingAt.
  ///
  /// In en, this message translates to:
  /// **'Working at {shop}'**
  String workingAt(Object shop);

  /// No description provided for @totalCuts.
  ///
  /// In en, this message translates to:
  /// **'Total cuts'**
  String get totalCuts;

  /// No description provided for @totalEarnings.
  ///
  /// In en, this message translates to:
  /// **'Total earnings'**
  String get totalEarnings;

  /// No description provided for @todayBookings.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayBookings;

  /// No description provided for @upcomingBookings.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcomingBookings;

  /// No description provided for @recentCuts.
  ///
  /// In en, this message translates to:
  /// **'RECENT CUTS'**
  String get recentCuts;

  /// No description provided for @noRecentCuts.
  ///
  /// In en, this message translates to:
  /// **'No cuts yet.'**
  String get noRecentCuts;

  /// No description provided for @weekday0.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get weekday0;

  /// No description provided for @weekday1.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get weekday1;

  /// No description provided for @weekday2.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get weekday2;

  /// No description provided for @weekday3.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get weekday3;

  /// No description provided for @weekday4.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get weekday4;

  /// No description provided for @weekday5.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get weekday5;

  /// No description provided for @weekday6.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get weekday6;

  /// No description provided for @currencyIqd.
  ///
  /// In en, this message translates to:
  /// **'{amount} IQD'**
  String currencyIqd(Object amount);

  /// No description provided for @timeAm.
  ///
  /// In en, this message translates to:
  /// **'AM'**
  String get timeAm;

  /// No description provided for @timePm.
  ///
  /// In en, this message translates to:
  /// **'PM'**
  String get timePm;

  /// No description provided for @barberOfWeek.
  ///
  /// In en, this message translates to:
  /// **'Barber of the Week'**
  String get barberOfWeek;

  /// No description provided for @quickBook.
  ///
  /// In en, this message translates to:
  /// **'Quick booking'**
  String get quickBook;

  /// No description provided for @quickBookSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Nearest shops · one-tap booking'**
  String get quickBookSubtitle;

  /// No description provided for @quickBookTitle.
  ///
  /// In en, this message translates to:
  /// **'QUICK BOOKING'**
  String get quickBookTitle;

  /// No description provided for @quickBookNoShops.
  ///
  /// In en, this message translates to:
  /// **'No shops available for quick booking right now.'**
  String get quickBookNoShops;

  /// No description provided for @noShopsInRadius.
  ///
  /// In en, this message translates to:
  /// **'No barbershops within 3 km of you.'**
  String get noShopsInRadius;

  /// No description provided for @browseAllShops.
  ///
  /// In en, this message translates to:
  /// **'BROWSE ALL SHOPS'**
  String get browseAllShops;

  /// No description provided for @findingNearby.
  ///
  /// In en, this message translates to:
  /// **'Finding shops near you…'**
  String get findingNearby;

  /// No description provided for @youreBooking.
  ///
  /// In en, this message translates to:
  /// **'YOU\'RE BOOKING'**
  String get youreBooking;

  /// No description provided for @otherShopsNearby.
  ///
  /// In en, this message translates to:
  /// **'OTHER SHOPS NEARBY'**
  String get otherShopsNearby;

  /// No description provided for @recommendedBadge.
  ///
  /// In en, this message translates to:
  /// **'RECOMMENDED'**
  String get recommendedBadge;

  /// No description provided for @book.
  ///
  /// In en, this message translates to:
  /// **'BOOK'**
  String get book;

  /// No description provided for @customize.
  ///
  /// In en, this message translates to:
  /// **'Customize'**
  String get customize;

  /// No description provided for @quickBookHint.
  ///
  /// In en, this message translates to:
  /// **'The barber confirms your request.'**
  String get quickBookHint;

  /// No description provided for @locationOffBanner.
  ///
  /// In en, this message translates to:
  /// **'Location is off — showing top shops instead of the nearest.'**
  String get locationOffBanner;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'USE MY LOCATION'**
  String get useMyLocation;

  /// No description provided for @distanceKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String distanceKm(Object km);

  /// No description provided for @distanceM.
  ///
  /// In en, this message translates to:
  /// **'{m} m'**
  String distanceM(Object m);

  /// No description provided for @dayToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dayToday;

  /// No description provided for @dayTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get dayTomorrow;

  /// No description provided for @dayAfterTomorrow.
  ///
  /// In en, this message translates to:
  /// **'After tomorrow'**
  String get dayAfterTomorrow;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'ckb', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'ckb':
      return AppLocalizationsCkb();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
