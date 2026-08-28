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

  /// No description provided for @browseWithoutAccount.
  ///
  /// In en, this message translates to:
  /// **'Just looking around'**
  String get browseWithoutAccount;

  /// No description provided for @signInRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'Create an account or sign in to book appointments, leave reviews, and keep track of your visits.'**
  String get signInRequiredBody;

  /// No description provided for @signInAction.
  ///
  /// In en, this message translates to:
  /// **'SIGN IN'**
  String get signInAction;

  /// No description provided for @signInForBookings.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your bookings.'**
  String get signInForBookings;

  /// No description provided for @signInForProfile.
  ///
  /// In en, this message translates to:
  /// **'Sign in to manage your account.'**
  String get signInForProfile;

  /// No description provided for @errSlotTaken.
  ///
  /// In en, this message translates to:
  /// **'That time was just taken. Pick another slot.'**
  String get errSlotTaken;

  /// No description provided for @errOutsideHours.
  ///
  /// In en, this message translates to:
  /// **'That time is outside opening hours.'**
  String get errOutsideHours;

  /// No description provided for @errBookingNotLive.
  ///
  /// In en, this message translates to:
  /// **'This booking can no longer earn a referral discount.'**
  String get errBookingNotLive;

  /// No description provided for @errAlreadyCancelled.
  ///
  /// In en, this message translates to:
  /// **'This reservation can no longer be cancelled.'**
  String get errAlreadyCancelled;

  /// No description provided for @errAlreadyDecided.
  ///
  /// In en, this message translates to:
  /// **'This request was already handled.'**
  String get errAlreadyDecided;

  /// No description provided for @errNameRejected.
  ///
  /// In en, this message translates to:
  /// **'This name isn\'t allowed. Please choose another.'**
  String get errNameRejected;

  /// No description provided for @errNameAlreadySet.
  ///
  /// In en, this message translates to:
  /// **'Your name has already been set.'**
  String get errNameAlreadySet;

  /// No description provided for @errAlreadyInReferral.
  ///
  /// In en, this message translates to:
  /// **'This booking is already part of a referral.'**
  String get errAlreadyInReferral;

  /// No description provided for @errNoReferral.
  ///
  /// In en, this message translates to:
  /// **'This booking is not part of a referral.'**
  String get errNoReferral;

  /// No description provided for @errReferralCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'That code is no longer valid.'**
  String get errReferralCodeInvalid;

  /// No description provided for @errReferralSelf.
  ///
  /// In en, this message translates to:
  /// **'You can\'t use your own code.'**
  String get errReferralSelf;

  /// No description provided for @errNotABarber.
  ///
  /// In en, this message translates to:
  /// **'You\'re not registered as a barber.'**
  String get errNotABarber;

  /// No description provided for @errBadCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid credentials.'**
  String get errBadCredentials;

  /// No description provided for @errSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Please sign in again.'**
  String get errSessionExpired;

  /// No description provided for @errBusyRetry.
  ///
  /// In en, this message translates to:
  /// **'The service is busy. Please try again in a moment.'**
  String get errBusyRetry;

  /// No description provided for @errGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errGeneric;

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

  /// No description provided for @sectionSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get sectionSupport;

  /// No description provided for @sectionAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get sectionAccount;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @nameScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s your name?'**
  String get nameScreenTitle;

  /// No description provided for @nameScreenBody.
  ///
  /// In en, this message translates to:
  /// **'This is how barbers will see you. Your name is set once and can\'t be changed later, so pick the one you want to keep.'**
  String get nameScreenBody;

  /// No description provided for @nameContinue.
  ///
  /// In en, this message translates to:
  /// **'CONTINUE'**
  String get nameContinue;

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

  /// No description provided for @month1.
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get month1;

  /// No description provided for @month2.
  ///
  /// In en, this message translates to:
  /// **'February'**
  String get month2;

  /// No description provided for @month3.
  ///
  /// In en, this message translates to:
  /// **'March'**
  String get month3;

  /// No description provided for @month4.
  ///
  /// In en, this message translates to:
  /// **'April'**
  String get month4;

  /// No description provided for @month5.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get month5;

  /// No description provided for @month6.
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get month6;

  /// No description provided for @month7.
  ///
  /// In en, this message translates to:
  /// **'July'**
  String get month7;

  /// No description provided for @month8.
  ///
  /// In en, this message translates to:
  /// **'August'**
  String get month8;

  /// No description provided for @month9.
  ///
  /// In en, this message translates to:
  /// **'September'**
  String get month9;

  /// No description provided for @month10.
  ///
  /// In en, this message translates to:
  /// **'October'**
  String get month10;

  /// No description provided for @month11.
  ///
  /// In en, this message translates to:
  /// **'November'**
  String get month11;

  /// No description provided for @month12.
  ///
  /// In en, this message translates to:
  /// **'December'**
  String get month12;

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

  /// No description provided for @nextUp.
  ///
  /// In en, this message translates to:
  /// **'Next up'**
  String get nextUp;

  /// No description provided for @startingNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get startingNow;

  /// No description provided for @inProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get inProgressLabel;

  /// No description provided for @startsInMin.
  ///
  /// In en, this message translates to:
  /// **'in {count} min'**
  String startsInMin(Object count);

  /// No description provided for @startsInHours.
  ///
  /// In en, this message translates to:
  /// **'in {count} h'**
  String startsInHours(Object count);

  /// No description provided for @startsInDays.
  ///
  /// In en, this message translates to:
  /// **'in {count} d'**
  String startsInDays(Object count);

  /// No description provided for @nothingLeftToday.
  ///
  /// In en, this message translates to:
  /// **'Nothing left today'**
  String get nothingLeftToday;

  /// No description provided for @declineQuestion.
  ///
  /// In en, this message translates to:
  /// **'Decline this request?'**
  String get declineQuestion;

  /// No description provided for @declineBody.
  ///
  /// In en, this message translates to:
  /// **'{customer} will be told their {service} booking wasn\'t accepted.'**
  String declineBody(Object customer, Object service);

  /// No description provided for @expectedToday.
  ///
  /// In en, this message translates to:
  /// **'Expected today'**
  String get expectedToday;

  /// No description provided for @reservationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Reservations'**
  String get reservationsLabel;

  /// No description provided for @nDone.
  ///
  /// In en, this message translates to:
  /// **'{count} done'**
  String nDone(Object count);

  /// No description provided for @allClearToday.
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get allClearToday;

  /// No description provided for @ifAllAccepted.
  ///
  /// In en, this message translates to:
  /// **'if all accepted'**
  String get ifAllAccepted;

  /// No description provided for @newRequests.
  ///
  /// In en, this message translates to:
  /// **'New requests'**
  String get newRequests;

  /// No description provided for @todaysReservations.
  ///
  /// In en, this message translates to:
  /// **'Today\'s reservations'**
  String get todaysReservations;

  /// No description provided for @avgPerCut.
  ///
  /// In en, this message translates to:
  /// **'Avg / cut'**
  String get avgPerCut;

  /// No description provided for @pendingRequests.
  ///
  /// In en, this message translates to:
  /// **'Pending requests'**
  String get pendingRequests;

  /// No description provided for @requestAccepted.
  ///
  /// In en, this message translates to:
  /// **'Request accepted'**
  String get requestAccepted;

  /// No description provided for @requestDeclined.
  ///
  /// In en, this message translates to:
  /// **'Request declined'**
  String get requestDeclined;

  /// No description provided for @bringAFriend.
  ///
  /// In en, this message translates to:
  /// **'Bring a friend'**
  String get bringAFriend;

  /// No description provided for @bringAFriendOffer.
  ///
  /// In en, this message translates to:
  /// **'You and a friend each get {amount} off'**
  String bringAFriendOffer(Object amount);

  /// No description provided for @bringAFriendHow.
  ///
  /// In en, this message translates to:
  /// **'Share your code, book together, then both scan the barber\'s code at the shop.'**
  String get bringAFriendHow;

  /// No description provided for @yourInviteCode.
  ///
  /// In en, this message translates to:
  /// **'Your invite code'**
  String get yourInviteCode;

  /// No description provided for @shareCode.
  ///
  /// In en, this message translates to:
  /// **'Share code'**
  String get shareCode;

  /// No description provided for @codeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get codeCopied;

  /// No description provided for @haveACode.
  ///
  /// In en, this message translates to:
  /// **'Have a friend\'s code?'**
  String get haveACode;

  /// No description provided for @enterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter code'**
  String get enterCode;

  /// No description provided for @joinWithCode.
  ///
  /// In en, this message translates to:
  /// **'Use code'**
  String get joinWithCode;

  /// No description provided for @friendJoined.
  ///
  /// In en, this message translates to:
  /// **'Your friend joined'**
  String get friendJoined;

  /// No description provided for @waitingForFriend.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a friend to use your code'**
  String get waitingForFriend;

  /// No description provided for @scanAtShop.
  ///
  /// In en, this message translates to:
  /// **'Scan at the shop'**
  String get scanAtShop;

  /// No description provided for @scanBarberCode.
  ///
  /// In en, this message translates to:
  /// **'Scan the barber\'s code'**
  String get scanBarberCode;

  /// No description provided for @youScanned.
  ///
  /// In en, this message translates to:
  /// **'You\'ve scanned'**
  String get youScanned;

  /// No description provided for @friendScannedYet.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your friend to scan'**
  String get friendScannedYet;

  /// No description provided for @discountApplied.
  ///
  /// In en, this message translates to:
  /// **'Discount applied'**
  String get discountApplied;

  /// No description provided for @discountEarned.
  ///
  /// In en, this message translates to:
  /// **'You each got {amount} off'**
  String discountEarned(Object amount);

  /// No description provided for @referralVoided.
  ///
  /// In en, this message translates to:
  /// **'This offer is no longer available'**
  String get referralVoided;

  /// No description provided for @showThisCode.
  ///
  /// In en, this message translates to:
  /// **'Show this to your customers'**
  String get showThisCode;

  /// No description provided for @referralCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Bring-a-friend check-in'**
  String get referralCheckIn;

  /// No description provided for @qrRefreshes.
  ///
  /// In en, this message translates to:
  /// **'This code refreshes automatically'**
  String get qrRefreshes;

  /// No description provided for @bothMustScan.
  ///
  /// In en, this message translates to:
  /// **'Both friends scan this code to get {amount} off each'**
  String bothMustScan(Object amount);

  /// No description provided for @youPay.
  ///
  /// In en, this message translates to:
  /// **'You pay'**
  String get youPay;

  /// No description provided for @wasPrice.
  ///
  /// In en, this message translates to:
  /// **'was {amount}'**
  String wasPrice(Object amount);

  /// No description provided for @bookForTwo.
  ///
  /// In en, this message translates to:
  /// **'Book for two'**
  String get bookForTwo;

  /// No description provided for @bookForTwoSub.
  ///
  /// In en, this message translates to:
  /// **'You and a friend, {amount} off each'**
  String bookForTwoSub(Object amount);

  /// No description provided for @yourCut.
  ///
  /// In en, this message translates to:
  /// **'Your cut'**
  String get yourCut;

  /// No description provided for @friendsCut.
  ///
  /// In en, this message translates to:
  /// **'Friend\'s cut'**
  String get friendsCut;

  /// No description provided for @friendsName.
  ///
  /// In en, this message translates to:
  /// **'Friend\'s name (optional)'**
  String get friendsName;

  /// No description provided for @friendsNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Karwan'**
  String get friendsNameHint;

  /// No description provided for @doubleSummary.
  ///
  /// In en, this message translates to:
  /// **'2 cuts · {total} · save {saved}'**
  String doubleSummary(Object total, Object saved);

  /// No description provided for @confirmDouble.
  ///
  /// In en, this message translates to:
  /// **'Book both · {total}'**
  String confirmDouble(Object total);

  /// No description provided for @doubleBooked.
  ///
  /// In en, this message translates to:
  /// **'Booked for two!'**
  String get doubleBooked;

  /// No description provided for @doubleBadge.
  ///
  /// In en, this message translates to:
  /// **'DOUBLE'**
  String get doubleBadge;

  /// No description provided for @pickTwoServices.
  ///
  /// In en, this message translates to:
  /// **'Pick a service for each of you'**
  String get pickTwoServices;

  /// No description provided for @friendDeal.
  ///
  /// In en, this message translates to:
  /// **'BRING A FRIEND'**
  String get friendDeal;

  /// No description provided for @amountOff.
  ///
  /// In en, this message translates to:
  /// **'{amount} OFF'**
  String amountOff(Object amount);

  /// No description provided for @limitedDeal.
  ///
  /// In en, this message translates to:
  /// **'LIMITED DEAL'**
  String get limitedDeal;

  /// No description provided for @bookForTwoBanner.
  ///
  /// In en, this message translates to:
  /// **'Book for two and you each save {amount}'**
  String bookForTwoBanner(Object amount);

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String appVersion(Object version);

  /// No description provided for @doubleDealLabel.
  ///
  /// In en, this message translates to:
  /// **'BRING-A-FRIEND DEAL'**
  String get doubleDealLabel;

  /// No description provided for @yourCutLabel.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get yourCutLabel;

  /// No description provided for @totalForTwo.
  ///
  /// In en, this message translates to:
  /// **'Total for two'**
  String get totalForTwo;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingStart;

  /// No description provided for @replayTour.
  ///
  /// In en, this message translates to:
  /// **'Replay the tour'**
  String get replayTour;

  /// No description provided for @obCustomer1Title.
  ///
  /// In en, this message translates to:
  /// **'Find your barbershop'**
  String get obCustomer1Title;

  /// No description provided for @obCustomer1Body.
  ///
  /// In en, this message translates to:
  /// **'Search the city or let us pick the nearest shops to you.'**
  String get obCustomer1Body;

  /// No description provided for @obCustomer2Title.
  ///
  /// In en, this message translates to:
  /// **'Book in seconds'**
  String get obCustomer2Title;

  /// No description provided for @obCustomer2Body.
  ///
  /// In en, this message translates to:
  /// **'Pick a service, a barber and a time. The barber confirms it.'**
  String get obCustomer2Body;

  /// No description provided for @obCustomer3Title.
  ///
  /// In en, this message translates to:
  /// **'Bring a friend, both save'**
  String get obCustomer3Title;

  /// No description provided for @obCustomer3Body.
  ///
  /// In en, this message translates to:
  /// **'Book two cuts together at taking-part shops and you each get money off.'**
  String get obCustomer3Body;

  /// No description provided for @obCustomer4Title.
  ///
  /// In en, this message translates to:
  /// **'Never miss a cut'**
  String get obCustomer4Title;

  /// No description provided for @obCustomer4Body.
  ///
  /// In en, this message translates to:
  /// **'Your bookings live in one place, and we remind you before you\'re due.'**
  String get obCustomer4Body;

  /// No description provided for @obBarber1Title.
  ///
  /// In en, this message translates to:
  /// **'Your requests'**
  String get obBarber1Title;

  /// No description provided for @obBarber1Body.
  ///
  /// In en, this message translates to:
  /// **'New booking requests land here. Accept or decline in one tap.'**
  String get obBarber1Body;

  /// No description provided for @obBarber2Title.
  ///
  /// In en, this message translates to:
  /// **'Your day at a glance'**
  String get obBarber2Title;

  /// No description provided for @obBarber2Body.
  ///
  /// In en, this message translates to:
  /// **'See today\'s appointments in order, or switch on auto-approve to confirm them for you.'**
  String get obBarber2Body;

  /// No description provided for @obBarber3Title.
  ///
  /// In en, this message translates to:
  /// **'Know your business'**
  String get obBarber3Title;

  /// No description provided for @obBarber3Body.
  ///
  /// In en, this message translates to:
  /// **'Track your cuts, your earnings and the customers who keep coming back.'**
  String get obBarber3Body;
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
