import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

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
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Thriio'**
  String get appName;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Thriio'**
  String get welcome;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get login;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @browseAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Browse as Guest'**
  String get browseAsGuest;

  /// No description provided for @workshopBuyer.
  ///
  /// In en, this message translates to:
  /// **'Workshop Buyer'**
  String get workshopBuyer;

  /// No description provided for @sellerCompany.
  ///
  /// In en, this message translates to:
  /// **'Seller Company'**
  String get sellerCompany;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @navRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get navRequests;

  /// No description provided for @navOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get navOrders;

  /// No description provided for @navAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get navAccount;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @cart.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get cart;

  /// No description provided for @cartWithCount.
  ///
  /// In en, this message translates to:
  /// **'Cart, {count} items'**
  String cartWithCount(int count);

  /// No description provided for @homeBannerTaglineLine1.
  ///
  /// In en, this message translates to:
  /// **'Right Parts.'**
  String get homeBannerTaglineLine1;

  /// No description provided for @homeBannerTaglineLine2.
  ///
  /// In en, this message translates to:
  /// **'Smarter'**
  String get homeBannerTaglineLine2;

  /// No description provided for @homeBannerTaglineLine3.
  ///
  /// In en, this message translates to:
  /// **'Connections.'**
  String get homeBannerTaglineLine3;

  /// No description provided for @homeBannerVerifiedSellers.
  ///
  /// In en, this message translates to:
  /// **'Verified Sellers'**
  String get homeBannerVerifiedSellers;

  /// No description provided for @homeBannerFastDelivery.
  ///
  /// In en, this message translates to:
  /// **'Fast Delivery'**
  String get homeBannerFastDelivery;

  /// No description provided for @homeBannerQualityParts.
  ///
  /// In en, this message translates to:
  /// **'Quality Parts'**
  String get homeBannerQualityParts;

  /// No description provided for @homeBannerFitTitle.
  ///
  /// In en, this message translates to:
  /// **'Parts that fit your car'**
  String get homeBannerFitTitle;

  /// No description provided for @homeBannerFitSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select your vehicle and see only compatible parts.'**
  String get homeBannerFitSubtitle;

  /// No description provided for @homeBannerSellTitle.
  ///
  /// In en, this message translates to:
  /// **'Sell parts with AI'**
  String get homeBannerSellTitle;

  /// No description provided for @homeBannerSellSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Take a photo. We identify the part and suggest a price.'**
  String get homeBannerSellSubtitle;

  /// No description provided for @homeBannerSlideLabel.
  ///
  /// In en, this message translates to:
  /// **'Slide {current} of {total}'**
  String homeBannerSlideLabel(int current, int total);

  /// No description provided for @homeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search parts or OEM number'**
  String get homeSearchHint;

  /// No description provided for @homeSearchByPhoto.
  ///
  /// In en, this message translates to:
  /// **'Search by photo'**
  String get homeSearchByPhoto;

  /// No description provided for @homeSelectVehicleTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Your Vehicle'**
  String get homeSelectVehicleTitle;

  /// No description provided for @homeSelectVehicleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose make, model, year and engine'**
  String get homeSelectVehicleSubtitle;

  /// No description provided for @homeShopByCategory.
  ///
  /// In en, this message translates to:
  /// **'Shop by Category'**
  String get homeShopByCategory;

  /// No description provided for @homeViewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get homeViewAll;

  /// No description provided for @categoryEngineParts.
  ///
  /// In en, this message translates to:
  /// **'Engine Parts'**
  String get categoryEngineParts;

  /// No description provided for @categoryElectrical.
  ///
  /// In en, this message translates to:
  /// **'Electrical'**
  String get categoryElectrical;

  /// No description provided for @categorySuspension.
  ///
  /// In en, this message translates to:
  /// **'Suspension'**
  String get categorySuspension;

  /// No description provided for @categoryBodyParts.
  ///
  /// In en, this message translates to:
  /// **'Body Parts'**
  String get categoryBodyParts;

  /// No description provided for @categoryLighting.
  ///
  /// In en, this message translates to:
  /// **'Lighting'**
  String get categoryLighting;

  /// No description provided for @categoryFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get categoryFilters;

  /// No description provided for @categoryBeltsDrive.
  ///
  /// In en, this message translates to:
  /// **'Belts & Drive'**
  String get categoryBeltsDrive;

  /// No description provided for @categoryMore.
  ///
  /// In en, this message translates to:
  /// **'More Categories'**
  String get categoryMore;

  /// No description provided for @homeFeaturedParts.
  ///
  /// In en, this message translates to:
  /// **'Featured Parts'**
  String get homeFeaturedParts;

  /// No description provided for @partVerifiedSeller.
  ///
  /// In en, this message translates to:
  /// **'Verified Seller'**
  String get partVerifiedSeller;

  /// No description provided for @partConditionNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get partConditionNew;

  /// No description provided for @partConditionUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get partConditionUsed;

  /// No description provided for @partAddToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get partAddToCart;

  /// No description provided for @partAddedToCart.
  ///
  /// In en, this message translates to:
  /// **'{name} added to cart'**
  String partAddedToCart(String name);

  /// No description provided for @partAddToFavourites.
  ///
  /// In en, this message translates to:
  /// **'Add to favourites'**
  String get partAddToFavourites;

  /// No description provided for @partRemoveFromFavourites.
  ///
  /// In en, this message translates to:
  /// **'Remove from favourites'**
  String get partRemoveFromFavourites;

  /// No description provided for @homeRequestPartTitle.
  ///
  /// In en, this message translates to:
  /// **'Request a Part'**
  String get homeRequestPartTitle;

  /// No description provided for @homeRequestPartSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Can\'t find what you need? Send a request to multiple sellers.'**
  String get homeRequestPartSubtitle;

  /// No description provided for @homeCreateRequest.
  ///
  /// In en, this message translates to:
  /// **'Create Request'**
  String get homeCreateRequest;

  /// No description provided for @drawerLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in or create an account'**
  String get drawerLoginTitle;

  /// No description provided for @drawerLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Buy and sell car parts, track orders, save vehicles.'**
  String get drawerLoginSubtitle;

  /// No description provided for @drawerLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get drawerLanguage;

  /// No description provided for @drawerForBusinesses.
  ///
  /// In en, this message translates to:
  /// **'For businesses'**
  String get drawerForBusinesses;

  /// No description provided for @drawerRegisterWorkshop.
  ///
  /// In en, this message translates to:
  /// **'Register your workshop'**
  String get drawerRegisterWorkshop;

  /// No description provided for @drawerRegisterWorkshopSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Buy parts for your workshop'**
  String get drawerRegisterWorkshopSubtitle;

  /// No description provided for @drawerBecomeSeller.
  ///
  /// In en, this message translates to:
  /// **'Sell automotive parts'**
  String get drawerBecomeSeller;

  /// No description provided for @drawerBecomeSellerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open a verified seller account'**
  String get drawerBecomeSellerSubtitle;

  /// No description provided for @accountTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get accountTypeTitle;

  /// No description provided for @accountTypeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the account that fits your business'**
  String get accountTypeSubtitle;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @loginWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get loginWelcomeBack;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address'**
  String get emailHint;

  /// No description provided for @orContinueWith.
  ///
  /// In en, this message translates to:
  /// **'Or continue with'**
  String get orContinueWith;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get emailInvalid;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in with your email. No password needed.'**
  String get loginSubtitle;

  /// No description provided for @loginContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get loginContinue;

  /// No description provided for @loginEmailHelp.
  ///
  /// In en, this message translates to:
  /// **'We\'ll email you a 6-digit code.'**
  String get loginEmailHelp;

  /// No description provided for @codeTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify Your Email'**
  String get codeTitle;

  /// No description provided for @codeFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get codeFieldLabel;

  /// No description provided for @codeVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify Email'**
  String get codeVerify;

  /// No description provided for @codeResend.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get codeResend;

  /// No description provided for @codeResent.
  ///
  /// In en, this message translates to:
  /// **'A new code is on its way.'**
  String get codeResent;

  /// No description provided for @codeChangeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change Email Address'**
  String get codeChangeEmail;

  /// No description provided for @codeRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code'**
  String get codeRequired;

  /// No description provided for @codeInvalid.
  ///
  /// In en, this message translates to:
  /// **'That code isn\'t right. Please check the email and try again.'**
  String get codeInvalid;

  /// No description provided for @codeExpired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired. Tap Resend code to get a new one.'**
  String get codeExpired;

  /// No description provided for @codeTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Please wait a few minutes and try again.'**
  String get codeTooManyAttempts;

  /// No description provided for @authNetworkError.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your internet and try again.'**
  String get authNetworkError;

  /// No description provided for @loginSuccess.
  ///
  /// In en, this message translates to:
  /// **'You\'re logged in.'**
  String get loginSuccess;

  /// No description provided for @socialComingSoon.
  ///
  /// In en, this message translates to:
  /// **'{provider} sign-in is coming soon.'**
  String socialComingSoon(String provider);

  /// No description provided for @codeSentTo.
  ///
  /// In en, this message translates to:
  /// **'We\'ve sent a 6-digit verification code to'**
  String get codeSentTo;

  /// No description provided for @codeDidntReceive.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t receive the code?'**
  String get codeDidntReceive;

  /// No description provided for @registerWorkshopTitle.
  ///
  /// In en, this message translates to:
  /// **'Register Your Workshop'**
  String get registerWorkshopTitle;

  /// No description provided for @registerWorkshopSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Buy parts for your workshop and keep every invoice in one place.'**
  String get registerWorkshopSubtitle;

  /// No description provided for @registerQuickSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up faster with'**
  String get registerQuickSignUp;

  /// No description provided for @registerOrFillDetails.
  ///
  /// In en, this message translates to:
  /// **'Or enter your details'**
  String get registerOrFillDetails;

  /// No description provided for @registerSectionWorkshop.
  ///
  /// In en, this message translates to:
  /// **'Workshop details'**
  String get registerSectionWorkshop;

  /// No description provided for @registerSectionContact.
  ///
  /// In en, this message translates to:
  /// **'Contact person'**
  String get registerSectionContact;

  /// No description provided for @registerSectionBilling.
  ///
  /// In en, this message translates to:
  /// **'Billing address'**
  String get registerSectionBilling;

  /// No description provided for @registerSectionDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery address'**
  String get registerSectionDelivery;

  /// No description provided for @workshopNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Workshop name'**
  String get workshopNameLabel;

  /// No description provided for @workshopNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Garage Dupont'**
  String get workshopNameHint;

  /// No description provided for @siretLabel.
  ///
  /// In en, this message translates to:
  /// **'SIRET number'**
  String get siretLabel;

  /// No description provided for @siretHint.
  ///
  /// In en, this message translates to:
  /// **'14 digits'**
  String get siretHint;

  /// No description provided for @siretInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter the 14-digit SIRET number'**
  String get siretInvalid;

  /// No description provided for @companyNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Company registration number'**
  String get companyNumberLabel;

  /// No description provided for @companyNumberHint.
  ///
  /// In en, this message translates to:
  /// **'As shown on your registration'**
  String get companyNumberHint;

  /// No description provided for @vatLabel.
  ///
  /// In en, this message translates to:
  /// **'VAT number (optional)'**
  String get vatLabel;

  /// No description provided for @vatHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. FR12345678901'**
  String get vatHint;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullNameLabel;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get fullNameHint;

  /// No description provided for @emailAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailAddressLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number (optional)'**
  String get phoneLabel;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. +33 6 12 34 56 78'**
  String get phoneHint;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get phoneInvalid;

  /// No description provided for @countryLabel.
  ///
  /// In en, this message translates to:
  /// **'Country / Region'**
  String get countryLabel;

  /// No description provided for @addressLine1Label.
  ///
  /// In en, this message translates to:
  /// **'Street address'**
  String get addressLine1Label;

  /// No description provided for @addressLine1Hint.
  ///
  /// In en, this message translates to:
  /// **'Number and street'**
  String get addressLine1Hint;

  /// No description provided for @addressLine2Label.
  ///
  /// In en, this message translates to:
  /// **'Apartment, unit, etc. (optional)'**
  String get addressLine2Label;

  /// No description provided for @addressLine2Hint.
  ///
  /// In en, this message translates to:
  /// **'Building, floor, unit'**
  String get addressLine2Hint;

  /// No description provided for @postalCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Postal code'**
  String get postalCodeLabel;

  /// No description provided for @postalCodeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 75001'**
  String get postalCodeHint;

  /// No description provided for @postalCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid postal code'**
  String get postalCodeInvalid;

  /// No description provided for @cityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get cityLabel;

  /// No description provided for @cityHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Paris'**
  String get cityHint;

  /// No description provided for @deliverySameAsBilling.
  ///
  /// In en, this message translates to:
  /// **'Same as billing address'**
  String get deliverySameAsBilling;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get fieldRequired;

  /// No description provided for @termsAgreement.
  ///
  /// In en, this message translates to:
  /// **'I agree to the Terms of Service and Privacy Policy'**
  String get termsAgreement;

  /// No description provided for @termsRequired.
  ///
  /// In en, this message translates to:
  /// **'Please accept the terms to continue'**
  String get termsRequired;

  /// No description provided for @registerCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get registerCreateAccount;

  /// No description provided for @registerEmailHelp.
  ///
  /// In en, this message translates to:
  /// **'We\'ll email you a code to verify this address.'**
  String get registerEmailHelp;

  /// No description provided for @registerFixErrors.
  ///
  /// In en, this message translates to:
  /// **'Please check the highlighted fields.'**
  String get registerFixErrors;

  /// No description provided for @emailAlreadyUsed.
  ///
  /// In en, this message translates to:
  /// **'This email is already used by a Thriio account. Please use a different email.'**
  String get emailAlreadyUsed;

  /// No description provided for @registerSuccess.
  ///
  /// In en, this message translates to:
  /// **'Workshop account created. Welcome to Thriio!'**
  String get registerSuccess;

  /// No description provided for @socialFilled.
  ///
  /// In en, this message translates to:
  /// **'Details added from {provider}. Please complete the rest.'**
  String socialFilled(String provider);

  /// No description provided for @registerHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get registerHaveAccount;

  /// No description provided for @countryFrance.
  ///
  /// In en, this message translates to:
  /// **'France'**
  String get countryFrance;

  /// No description provided for @countryBelgium.
  ///
  /// In en, this message translates to:
  /// **'Belgium'**
  String get countryBelgium;

  /// No description provided for @countryLuxembourg.
  ///
  /// In en, this message translates to:
  /// **'Luxembourg'**
  String get countryLuxembourg;

  /// No description provided for @countrySwitzerland.
  ///
  /// In en, this message translates to:
  /// **'Switzerland'**
  String get countrySwitzerland;

  /// No description provided for @countryMonaco.
  ///
  /// In en, this message translates to:
  /// **'Monaco'**
  String get countryMonaco;

  /// No description provided for @registerStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String registerStepOf(int current, int total);

  /// No description provided for @registerNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get registerNext;

  /// No description provided for @registerPrevious.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get registerPrevious;

  /// No description provided for @registerStepAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get registerStepAccount;

  /// No description provided for @registerStepWorkshop.
  ///
  /// In en, this message translates to:
  /// **'Workshop'**
  String get registerStepWorkshop;

  /// No description provided for @registerStepAddress.
  ///
  /// In en, this message translates to:
  /// **'Addresses'**
  String get registerStepAddress;

  /// No description provided for @registerStepAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get registerStepAccountTitle;

  /// No description provided for @registerStepWorkshopTitle.
  ///
  /// In en, this message translates to:
  /// **'Workshop details'**
  String get registerStepWorkshopTitle;

  /// No description provided for @registerStepWorkshopSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us about your business.'**
  String get registerStepWorkshopSubtitle;

  /// No description provided for @registerStepAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Addresses'**
  String get registerStepAddressTitle;

  /// No description provided for @registerStepAddressSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Where should we send invoices and parts?'**
  String get registerStepAddressSubtitle;

  /// No description provided for @registerStepVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get registerStepVerify;

  /// No description provided for @registerEmailVerified.
  ///
  /// In en, this message translates to:
  /// **'Email verified. Now tell us about your workshop.'**
  String get registerEmailVerified;

  /// No description provided for @registerAccountExistsTitle.
  ///
  /// In en, this message translates to:
  /// **'You already have an account'**
  String get registerAccountExistsTitle;

  /// No description provided for @registerAccountExistsBody.
  ///
  /// In en, this message translates to:
  /// **'This email is linked to an existing Thriio account. Log in to it, or use a different email to register your workshop.'**
  String get registerAccountExistsBody;

  /// No description provided for @registerUseAnotherEmail.
  ///
  /// In en, this message translates to:
  /// **'Use another email'**
  String get registerUseAnotherEmail;

  /// No description provided for @postalCodeNotFound.
  ///
  /// In en, this message translates to:
  /// **'This postal code doesn\'t exist in the selected country'**
  String get postalCodeNotFound;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @logoutCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get logoutCancel;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll need to log in again to use your account.'**
  String get logoutConfirmBody;

  /// No description provided for @logoutSuccess.
  ///
  /// In en, this message translates to:
  /// **'You\'re logged out.'**
  String get logoutSuccess;

  /// No description provided for @companyNumberAlreadyUsed.
  ///
  /// In en, this message translates to:
  /// **'A workshop with this SIRET / company number is already registered. Check the number, or log in to the existing account.'**
  String get companyNumberAlreadyUsed;

  /// No description provided for @accountWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Thriio'**
  String get accountWelcomeTitle;

  /// No description provided for @accountWelcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to manage your orders, save your vehicles and get a personalised experience.'**
  String get accountWelcomeSubtitle;

  /// No description provided for @accountSignInRegister.
  ///
  /// In en, this message translates to:
  /// **'Sign in / Register'**
  String get accountSignInRegister;

  /// No description provided for @accountNewToThriio.
  ///
  /// In en, this message translates to:
  /// **'New to Thriio? Create an account'**
  String get accountNewToThriio;

  /// No description provided for @accountMyOrders.
  ///
  /// In en, this message translates to:
  /// **'My orders'**
  String get accountMyOrders;

  /// No description provided for @accountWorkshopOrders.
  ///
  /// In en, this message translates to:
  /// **'Workshop orders'**
  String get accountWorkshopOrders;

  /// No description provided for @accountToPay.
  ///
  /// In en, this message translates to:
  /// **'To pay'**
  String get accountToPay;

  /// No description provided for @accountToShip.
  ///
  /// In en, this message translates to:
  /// **'To ship'**
  String get accountToShip;

  /// No description provided for @accountShipped.
  ///
  /// In en, this message translates to:
  /// **'Shipped'**
  String get accountShipped;

  /// No description provided for @accountToReview.
  ///
  /// In en, this message translates to:
  /// **'To review'**
  String get accountToReview;

  /// No description provided for @accountReturns.
  ///
  /// In en, this message translates to:
  /// **'Returns'**
  String get accountReturns;

  /// No description provided for @accountMyActivity.
  ///
  /// In en, this message translates to:
  /// **'My activity'**
  String get accountMyActivity;

  /// No description provided for @accountPurchasing.
  ///
  /// In en, this message translates to:
  /// **'Purchasing'**
  String get accountPurchasing;

  /// No description provided for @accountPartRequests.
  ///
  /// In en, this message translates to:
  /// **'Part requests'**
  String get accountPartRequests;

  /// No description provided for @accountSavedParts.
  ///
  /// In en, this message translates to:
  /// **'Saved parts'**
  String get accountSavedParts;

  /// No description provided for @accountMyVehicles.
  ///
  /// In en, this message translates to:
  /// **'My vehicles'**
  String get accountMyVehicles;

  /// No description provided for @accountSavedVehicles.
  ///
  /// In en, this message translates to:
  /// **'Saved vehicles'**
  String get accountSavedVehicles;

  /// No description provided for @accountInvoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get accountInvoices;

  /// No description provided for @accountQuickReorder.
  ///
  /// In en, this message translates to:
  /// **'Quick reorder'**
  String get accountQuickReorder;

  /// No description provided for @accountForBusinesses.
  ///
  /// In en, this message translates to:
  /// **'For businesses'**
  String get accountForBusinesses;

  /// No description provided for @accountSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & information'**
  String get accountSupport;

  /// No description provided for @accountSettingsSupport.
  ///
  /// In en, this message translates to:
  /// **'Settings & support'**
  String get accountSettingsSupport;

  /// No description provided for @accountHelp.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get accountHelp;

  /// No description provided for @accountTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get accountTerms;

  /// No description provided for @accountPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get accountPrivacyPolicy;

  /// No description provided for @accountAbout.
  ///
  /// In en, this message translates to:
  /// **'About Thriio'**
  String get accountAbout;

  /// No description provided for @accountMyAccount.
  ///
  /// In en, this message translates to:
  /// **'My account'**
  String get accountMyAccount;

  /// No description provided for @accountPersonalInfo.
  ///
  /// In en, this message translates to:
  /// **'Personal information'**
  String get accountPersonalInfo;

  /// No description provided for @accountSavedAddresses.
  ///
  /// In en, this message translates to:
  /// **'Saved addresses'**
  String get accountSavedAddresses;

  /// No description provided for @accountBusinessManagement.
  ///
  /// In en, this message translates to:
  /// **'Business management'**
  String get accountBusinessManagement;

  /// No description provided for @accountWorkshopInfo.
  ///
  /// In en, this message translates to:
  /// **'Workshop information'**
  String get accountWorkshopInfo;

  /// No description provided for @accountRepresentative.
  ///
  /// In en, this message translates to:
  /// **'Representative details'**
  String get accountRepresentative;

  /// No description provided for @accountRegistrationVat.
  ///
  /// In en, this message translates to:
  /// **'Business registration & VAT'**
  String get accountRegistrationVat;

  /// No description provided for @accountBillingDelivery.
  ///
  /// In en, this message translates to:
  /// **'Billing & delivery addresses'**
  String get accountBillingDelivery;

  /// No description provided for @accountNotificationPrefs.
  ///
  /// In en, this message translates to:
  /// **'Notification preferences'**
  String get accountNotificationPrefs;

  /// No description provided for @accountPrivacySecurity.
  ///
  /// In en, this message translates to:
  /// **'Privacy & security'**
  String get accountPrivacySecurity;

  /// No description provided for @accountEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get accountEditProfile;

  /// No description provided for @accountTypePersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal account'**
  String get accountTypePersonal;

  /// No description provided for @accountTypeWorkshop.
  ///
  /// In en, this message translates to:
  /// **'Workshop buyer'**
  String get accountTypeWorkshop;

  /// No description provided for @accountTypeSeller.
  ///
  /// In en, this message translates to:
  /// **'Seller account'**
  String get accountTypeSeller;

  /// No description provided for @accountSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get accountSignIn;

  /// No description provided for @accountSignInPrompt.
  ///
  /// In en, this message translates to:
  /// **'Sign in to unlock your experience'**
  String get accountSignInPrompt;

  /// No description provided for @accountAllOrders.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get accountAllOrders;

  /// No description provided for @accountNotProvided.
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get accountNotProvided;

  /// No description provided for @accountTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get accountTryAgain;

  /// No description provided for @authSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Please log in again.'**
  String get authSessionExpired;

  /// No description provided for @accountProfileSaved.
  ///
  /// In en, this message translates to:
  /// **'Your profile has been updated.'**
  String get accountProfileSaved;

  /// No description provided for @accountNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get accountNameRequired;

  /// No description provided for @accountEmailLocked.
  ///
  /// In en, this message translates to:
  /// **'This is the email you log in with, so it can’t be changed here.'**
  String get accountEmailLocked;

  /// No description provided for @accountSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get accountSaveChanges;

  /// No description provided for @accountPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get accountPhone;

  /// No description provided for @accountWorkshopName.
  ///
  /// In en, this message translates to:
  /// **'Workshop name'**
  String get accountWorkshopName;

  /// No description provided for @accountCompanyNumber.
  ///
  /// In en, this message translates to:
  /// **'SIRET / company number'**
  String get accountCompanyNumber;

  /// No description provided for @accountVatNumber.
  ///
  /// In en, this message translates to:
  /// **'VAT number'**
  String get accountVatNumber;

  /// No description provided for @accountAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get accountAddress;

  /// No description provided for @accountBillingAddress.
  ///
  /// In en, this message translates to:
  /// **'Billing address'**
  String get accountBillingAddress;

  /// No description provided for @accountDeliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Delivery address'**
  String get accountDeliveryAddress;

  /// No description provided for @accountEmptyOrders.
  ///
  /// In en, this message translates to:
  /// **'You haven’t placed any orders yet. They’ll appear here.'**
  String get accountEmptyOrders;

  /// No description provided for @accountEmptyToPay.
  ///
  /// In en, this message translates to:
  /// **'No orders waiting for payment.'**
  String get accountEmptyToPay;

  /// No description provided for @accountEmptyToShip.
  ///
  /// In en, this message translates to:
  /// **'No orders waiting to be shipped.'**
  String get accountEmptyToShip;

  /// No description provided for @accountEmptyShipped.
  ///
  /// In en, this message translates to:
  /// **'No orders on their way right now.'**
  String get accountEmptyShipped;

  /// No description provided for @accountEmptyToReview.
  ///
  /// In en, this message translates to:
  /// **'No orders waiting for your review.'**
  String get accountEmptyToReview;

  /// No description provided for @accountEmptyReturns.
  ///
  /// In en, this message translates to:
  /// **'You have no returns.'**
  String get accountEmptyReturns;

  /// No description provided for @accountEmptyInvoices.
  ///
  /// In en, this message translates to:
  /// **'No invoices yet. They’ll appear here after your first order.'**
  String get accountEmptyInvoices;

  /// No description provided for @accountEmptyQuickReorder.
  ///
  /// In en, this message translates to:
  /// **'Parts you’ve bought before will appear here, so you can order them again in one tap.'**
  String get accountEmptyQuickReorder;

  /// No description provided for @accountEmptyVehicles.
  ///
  /// In en, this message translates to:
  /// **'No saved vehicles yet. Saved vehicles make it faster to find parts that fit.'**
  String get accountEmptyVehicles;

  /// No description provided for @accountEmptySavedParts.
  ///
  /// In en, this message translates to:
  /// **'No saved parts yet. Parts you save will appear here.'**
  String get accountEmptySavedParts;

  /// No description provided for @accountEmptyRequests.
  ///
  /// In en, this message translates to:
  /// **'You haven’t requested any parts yet.'**
  String get accountEmptyRequests;

  /// No description provided for @accountEmptyAddresses.
  ///
  /// In en, this message translates to:
  /// **'No saved addresses yet.'**
  String get accountEmptyAddresses;

  /// No description provided for @accountLegalPending.
  ///
  /// In en, this message translates to:
  /// **'This document is being prepared and will be published here before Thriio launches.'**
  String get accountLegalPending;

  /// No description provided for @accountNotifyOrders.
  ///
  /// In en, this message translates to:
  /// **'Order updates'**
  String get accountNotifyOrders;

  /// No description provided for @accountNotifyOrdersBody.
  ///
  /// In en, this message translates to:
  /// **'Payment, shipping and delivery of your orders'**
  String get accountNotifyOrdersBody;

  /// No description provided for @accountNotifyRequests.
  ///
  /// In en, this message translates to:
  /// **'Part requests'**
  String get accountNotifyRequests;

  /// No description provided for @accountNotifyRequestsBody.
  ///
  /// In en, this message translates to:
  /// **'Replies to the parts you’ve requested'**
  String get accountNotifyRequestsBody;

  /// No description provided for @accountNotifyOffers.
  ///
  /// In en, this message translates to:
  /// **'Offers and news'**
  String get accountNotifyOffers;

  /// No description provided for @accountNotifyOffersBody.
  ///
  /// In en, this message translates to:
  /// **'Discounts and new features from Thriio'**
  String get accountNotifyOffersBody;

  /// No description provided for @accountSignInSecurity.
  ///
  /// In en, this message translates to:
  /// **'Sign-in and security'**
  String get accountSignInSecurity;

  /// No description provided for @accountSignInMethod.
  ///
  /// In en, this message translates to:
  /// **'How you log in'**
  String get accountSignInMethod;

  /// No description provided for @accountSignInMethodBody.
  ///
  /// In en, this message translates to:
  /// **'With a one-time code sent to your email, or with Google. Thriio has no password to steal or forget.'**
  String get accountSignInMethodBody;

  /// No description provided for @accountYourData.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get accountYourData;

  /// No description provided for @accountWhatWeStore.
  ///
  /// In en, this message translates to:
  /// **'What Thriio stores'**
  String get accountWhatWeStore;

  /// No description provided for @accountWhatWeStoreBody.
  ///
  /// In en, this message translates to:
  /// **'Your name, email and phone number. For workshops, also the business name, company and VAT numbers, and addresses.'**
  String get accountWhatWeStoreBody;

  /// No description provided for @accountYourRights.
  ///
  /// In en, this message translates to:
  /// **'Your rights'**
  String get accountYourRights;

  /// No description provided for @accountYourRightsBody.
  ///
  /// In en, this message translates to:
  /// **'Under the GDPR you can ask to see, correct, export or delete your personal data.'**
  String get accountYourRightsBody;

  /// No description provided for @accountAboutBody.
  ///
  /// In en, this message translates to:
  /// **'Thriio is a marketplace for vehicle parts. It helps workshops and drivers find the right part and connects them with sellers.'**
  String get accountAboutBody;

  /// No description provided for @helpLoginQ.
  ///
  /// In en, this message translates to:
  /// **'How do I log in?'**
  String get helpLoginQ;

  /// No description provided for @helpLoginA.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we’ll send you a 6-digit code. You can also use Google. There is no password.'**
  String get helpLoginA;

  /// No description provided for @helpCodeQ.
  ///
  /// In en, this message translates to:
  /// **'I didn’t receive my code'**
  String get helpCodeQ;

  /// No description provided for @helpCodeA.
  ///
  /// In en, this message translates to:
  /// **'Check your spam folder and that the email address is right. You can ask for a new code after 2 minutes. A code is valid for 5 minutes.'**
  String get helpCodeA;

  /// No description provided for @helpProfileQ.
  ///
  /// In en, this message translates to:
  /// **'How do I change my name or phone number?'**
  String get helpProfileQ;

  /// No description provided for @helpProfileA.
  ///
  /// In en, this message translates to:
  /// **'Open the Account tab and tap Manage profile, then Representative details. On a personal account, tap Edit profile.'**
  String get helpProfileA;

  /// No description provided for @helpLanguageQ.
  ///
  /// In en, this message translates to:
  /// **'How do I change the language?'**
  String get helpLanguageQ;

  /// No description provided for @helpLanguageA.
  ///
  /// In en, this message translates to:
  /// **'Tap the EN or FR button at the top of the Home or Account tab.'**
  String get helpLanguageA;

  /// No description provided for @helpSiretQ.
  ///
  /// In en, this message translates to:
  /// **'Why does it say my SIRET is already registered?'**
  String get helpSiretQ;

  /// No description provided for @helpSiretA.
  ///
  /// In en, this message translates to:
  /// **'Each workshop location can have one Thriio account. Check the number, or log in with the email that was used to register it.'**
  String get helpSiretA;

  /// No description provided for @accountManageProfile.
  ///
  /// In en, this message translates to:
  /// **'Manage profile'**
  String get accountManageProfile;

  /// No description provided for @accountBusinessDetails.
  ///
  /// In en, this message translates to:
  /// **'Business details'**
  String get accountBusinessDetails;

  /// No description provided for @accountAddresses.
  ///
  /// In en, this message translates to:
  /// **'Addresses'**
  String get accountAddresses;

  /// No description provided for @accountEmailVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified email'**
  String get accountEmailVerified;

  /// No description provided for @accountChangesSaved.
  ///
  /// In en, this message translates to:
  /// **'Your changes have been saved.'**
  String get accountChangesSaved;

  /// No description provided for @accountCountryLocked.
  ///
  /// In en, this message translates to:
  /// **'The country is set when the workshop is registered.'**
  String get accountCountryLocked;

  /// No description provided for @accountNoWorkshop.
  ///
  /// In en, this message translates to:
  /// **'This account has no workshop details.'**
  String get accountNoWorkshop;

  /// No description provided for @authAccountNotFound.
  ///
  /// In en, this message translates to:
  /// **'This email isn\'t registered. Check the address, or create an account from the Account tab.'**
  String get authAccountNotFound;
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
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
