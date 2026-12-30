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
  /// **'{count, plural, =1{Cart, 1 item} other{Cart, {count} items}}'**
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

  /// No description provided for @partConditionRefurbished.
  ///
  /// In en, this message translates to:
  /// **'Refurbished'**
  String get partConditionRefurbished;

  /// No description provided for @partDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Part details'**
  String get partDetailsTitle;

  /// No description provided for @partFits.
  ///
  /// In en, this message translates to:
  /// **'Fits'**
  String get partFits;

  /// No description provided for @partYearsFrom.
  ///
  /// In en, this message translates to:
  /// **'From {year}'**
  String partYearsFrom(String year);

  /// No description provided for @partYearsRange.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String partYearsRange(String from, String to);

  /// No description provided for @partFitmentNote.
  ///
  /// In en, this message translates to:
  /// **'Compatibility is given by the seller. Check the OEM number on your old part before ordering.'**
  String get partFitmentNote;

  /// No description provided for @partOemNumber.
  ///
  /// In en, this message translates to:
  /// **'OEM number'**
  String get partOemNumber;

  /// No description provided for @partCopyOem.
  ///
  /// In en, this message translates to:
  /// **'Copy the OEM number'**
  String get partCopyOem;

  /// No description provided for @partOemCopied.
  ///
  /// In en, this message translates to:
  /// **'OEM number copied'**
  String get partOemCopied;

  /// No description provided for @partDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get partDescription;

  /// No description provided for @partCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get partCategory;

  /// No description provided for @partSeller.
  ///
  /// In en, this message translates to:
  /// **'Seller'**
  String get partSeller;

  /// No description provided for @partSellerVerifiedBody.
  ///
  /// In en, this message translates to:
  /// **'Business checked by Thriio'**
  String get partSellerVerifiedBody;

  /// No description provided for @partInCart.
  ///
  /// In en, this message translates to:
  /// **'In cart'**
  String get partInCart;

  /// No description provided for @partNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'This part is no longer available'**
  String get partNotFoundTitle;

  /// No description provided for @partNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'It may have been sold. Search for another one.'**
  String get partNotFoundBody;

  /// No description provided for @partLoadError.
  ///
  /// In en, this message translates to:
  /// **'This part could not be loaded. Check your connection and try again.'**
  String get partLoadError;

  /// No description provided for @partPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo {index} of {total}'**
  String partPhoto(int index, int total);

  /// No description provided for @searchSuggestionFill.
  ///
  /// In en, this message translates to:
  /// **'Put in the search box'**
  String get searchSuggestionFill;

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
  /// **'Log in with your email, then your password or a code.'**
  String get loginSubtitle;

  /// No description provided for @loginContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get loginContinue;

  /// No description provided for @loginEmailHelp.
  ///
  /// In en, this message translates to:
  /// **'If you\'ve created a password we\'ll ask for it; otherwise we\'ll email you a 4-digit code.'**
  String get loginEmailHelp;

  /// No description provided for @codeTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify Your Email'**
  String get codeTitle;

  /// No description provided for @codeFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'4-digit code'**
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
  /// **'Enter the 4-digit code'**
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
  /// **'We\'ve sent a 4-digit verification code to'**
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
  /// **'VAT number'**
  String get vatLabel;

  /// No description provided for @vatHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. FR44732829320'**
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
  /// **'Phone number'**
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
  /// **'Start typing the street, e.g. Rue de la Paix'**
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
  /// **'This email is already registered. Log in instead, or use a different email.'**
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

  /// No description provided for @registrationNumberAlreadyUsed.
  ///
  /// In en, this message translates to:
  /// **'A seller with this SIRET / registration number has already applied. Check the number, or log in to the existing seller account.'**
  String get registrationNumberAlreadyUsed;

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

  /// No description provided for @accountProfileSentForApproval.
  ///
  /// In en, this message translates to:
  /// **'Sent to the Thriio team for approval. We will tell you here and by email when it is decided.'**
  String get accountProfileSentForApproval;

  /// No description provided for @accountProfilePending.
  ///
  /// In en, this message translates to:
  /// **'A change to your name or phone number is waiting for approval. Your details stay the same until then.'**
  String get accountProfilePending;

  /// No description provided for @profileNameApproved.
  ///
  /// In en, this message translates to:
  /// **'Your name is updated'**
  String get profileNameApproved;

  /// No description provided for @profilePhoneApproved.
  ///
  /// In en, this message translates to:
  /// **'Your phone number is updated'**
  String get profilePhoneApproved;

  /// No description provided for @profileBothApproved.
  ///
  /// In en, this message translates to:
  /// **'Your name and phone number are updated'**
  String get profileBothApproved;

  /// No description provided for @profileNameRefused.
  ///
  /// In en, this message translates to:
  /// **'Your name was not updated'**
  String get profileNameRefused;

  /// No description provided for @profilePhoneRefused.
  ///
  /// In en, this message translates to:
  /// **'Your phone number was not updated'**
  String get profilePhoneRefused;

  /// No description provided for @profileBothRefused.
  ///
  /// In en, this message translates to:
  /// **'Your name and phone number were not updated'**
  String get profileBothRefused;

  /// No description provided for @profileChangeApprovedBody.
  ///
  /// In en, this message translates to:
  /// **'The Thriio team approved your change.'**
  String get profileChangeApprovedBody;

  /// No description provided for @profileChangeRefusedBody.
  ///
  /// In en, this message translates to:
  /// **'The Thriio team refused your change. Your details stay the same.'**
  String get profileChangeRefusedBody;

  /// No description provided for @profileNewName.
  ///
  /// In en, this message translates to:
  /// **'New name: {name}'**
  String profileNewName(String name);

  /// No description provided for @profileNewPhone.
  ///
  /// In en, this message translates to:
  /// **'New phone number: {phone}'**
  String profileNewPhone(String phone);

  /// No description provided for @profileChangeReason.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String profileChangeReason(String reason);

  /// No description provided for @profileChangeOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get profileChangeOk;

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
  /// **'With your password if you\'ve created one, a one-time code sent to your email, or Google.'**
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
  /// **'Enter your email and tap Continue. If you\'ve created a password, enter it; otherwise we\'ll send you a 4-digit code. You can also use Google. Create or reset a password in Manage profile.'**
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

  /// No description provided for @legalDraftNotice.
  ///
  /// In en, this message translates to:
  /// **'Draft. This text is waiting for legal review and will change before Thriio launches.'**
  String get legalDraftNotice;

  /// No description provided for @photoProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile photo'**
  String get photoProfile;

  /// No description provided for @photoWorkshopLogo.
  ///
  /// In en, this message translates to:
  /// **'Workshop logo'**
  String get photoWorkshopLogo;

  /// No description provided for @photoTake.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get photoTake;

  /// No description provided for @photoChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get photoChoose;

  /// No description provided for @photoUploadFile.
  ///
  /// In en, this message translates to:
  /// **'Upload a file'**
  String get photoUploadFile;

  /// No description provided for @photoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get photoRemove;

  /// No description provided for @photoSaved.
  ///
  /// In en, this message translates to:
  /// **'Photo saved'**
  String get photoSaved;

  /// No description provided for @photoRemoved.
  ///
  /// In en, this message translates to:
  /// **'Photo removed'**
  String get photoRemoved;

  /// No description provided for @photoInvalid.
  ///
  /// In en, this message translates to:
  /// **'Choose a JPG, PNG, WebP or HEIC photo under 8 MB.'**
  String get photoInvalid;

  /// No description provided for @photoNeedsServer.
  ///
  /// In en, this message translates to:
  /// **'Photos need the Thriio server. Run the app with dev.json.'**
  String get photoNeedsServer;

  /// No description provided for @photoNoAccess.
  ///
  /// In en, this message translates to:
  /// **'Allow access to the camera or your photos in Settings, then try again.'**
  String get photoNoAccess;

  /// No description provided for @cartSellerNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Seller accounts can’t buy parts. Use a personal or workshop account.'**
  String get cartSellerNotAllowed;

  /// No description provided for @sellerRegTitle.
  ///
  /// In en, this message translates to:
  /// **'Garage Registration'**
  String get sellerRegTitle;

  /// No description provided for @sellerRegSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Register your garage / business and start selling on Thriio.'**
  String get sellerRegSubtitle;

  /// No description provided for @sellerStepDetails.
  ///
  /// In en, this message translates to:
  /// **'Business Details'**
  String get sellerStepDetails;

  /// No description provided for @sellerStepVerification.
  ///
  /// In en, this message translates to:
  /// **'Verification'**
  String get sellerStepVerification;

  /// No description provided for @sellerBusinessInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Business Information'**
  String get sellerBusinessInfoTitle;

  /// No description provided for @sellerBusinessInfoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us about your garage / business.'**
  String get sellerBusinessInfoSubtitle;

  /// No description provided for @sellerBusinessName.
  ///
  /// In en, this message translates to:
  /// **'Business Name'**
  String get sellerBusinessName;

  /// No description provided for @sellerBusinessNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Lyon Auto Garage'**
  String get sellerBusinessNameHint;

  /// No description provided for @sellerBusinessType.
  ///
  /// In en, this message translates to:
  /// **'Business Type'**
  String get sellerBusinessType;

  /// No description provided for @sellerTypePartsStore.
  ///
  /// In en, this message translates to:
  /// **'Automotive Parts Store'**
  String get sellerTypePartsStore;

  /// No description provided for @sellerTypeGarage.
  ///
  /// In en, this message translates to:
  /// **'Car Service & Parts'**
  String get sellerTypeGarage;

  /// No description provided for @sellerTypeDismantler.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Dismantler'**
  String get sellerTypeDismantler;

  /// No description provided for @sellerTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get sellerTypeOther;

  /// No description provided for @sellerContactPerson.
  ///
  /// In en, this message translates to:
  /// **'Contact Person'**
  String get sellerContactPerson;

  /// No description provided for @sellerBusinessEmail.
  ///
  /// In en, this message translates to:
  /// **'Business Email'**
  String get sellerBusinessEmail;

  /// No description provided for @sellerBusinessPhone.
  ///
  /// In en, this message translates to:
  /// **'Business Phone'**
  String get sellerBusinessPhone;

  /// No description provided for @sellerAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Business Address'**
  String get sellerAddressTitle;

  /// No description provided for @sellerAddressSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Where is your garage / business located?'**
  String get sellerAddressSubtitle;

  /// No description provided for @sellerCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get sellerCountry;

  /// No description provided for @sellerStreet.
  ///
  /// In en, this message translates to:
  /// **'Street Address'**
  String get sellerStreet;

  /// No description provided for @sellerCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get sellerCity;

  /// No description provided for @sellerPostalCode.
  ///
  /// In en, this message translates to:
  /// **'Postal Code'**
  String get sellerPostalCode;

  /// No description provided for @sellerSecureTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Information is Secure'**
  String get sellerSecureTitle;

  /// No description provided for @sellerSecureBody.
  ///
  /// In en, this message translates to:
  /// **'We keep your data safe and use it only for verification and account setup.'**
  String get sellerSecureBody;

  /// No description provided for @sellerSaveContinue.
  ///
  /// In en, this message translates to:
  /// **'Save & Continue'**
  String get sellerSaveContinue;

  /// No description provided for @sellerFinishLater.
  ///
  /// In en, this message translates to:
  /// **'Save and finish later'**
  String get sellerFinishLater;

  /// No description provided for @sellerSavedForLater.
  ///
  /// In en, this message translates to:
  /// **'Saved. Finish your verification any time from the Account tab.'**
  String get sellerSavedForLater;

  /// No description provided for @sellerAccountExistsBody.
  ///
  /// In en, this message translates to:
  /// **'This email already has a Thriio account. Log in with it, or use another email for your business.'**
  String get sellerAccountExistsBody;

  /// No description provided for @sellerVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Business Verification'**
  String get sellerVerifyTitle;

  /// No description provided for @sellerVerifySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your business to start selling securely on Thriio.'**
  String get sellerVerifySubtitle;

  /// No description provided for @sellerDetailsCompleted.
  ///
  /// In en, this message translates to:
  /// **'Business Details Completed'**
  String get sellerDetailsCompleted;

  /// No description provided for @sellerEditDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit Details'**
  String get sellerEditDetails;

  /// No description provided for @sellerTaxTitle.
  ///
  /// In en, this message translates to:
  /// **'Registration & Tax Details'**
  String get sellerTaxTitle;

  /// No description provided for @sellerRegistrationNumber.
  ///
  /// In en, this message translates to:
  /// **'Business Registration Number'**
  String get sellerRegistrationNumber;

  /// No description provided for @sellerRegistrationHintFr.
  ///
  /// In en, this message translates to:
  /// **'SIRET (14 digits)'**
  String get sellerRegistrationHintFr;

  /// No description provided for @sellerRegistrationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. BR/JA/2022/01567'**
  String get sellerRegistrationHint;

  /// No description provided for @sellerRegistrationInvalidFr.
  ///
  /// In en, this message translates to:
  /// **'Enter the 14-digit SIRET number.'**
  String get sellerRegistrationInvalidFr;

  /// No description provided for @sellerTaxStatus.
  ///
  /// In en, this message translates to:
  /// **'Tax Registration Status'**
  String get sellerTaxStatus;

  /// No description provided for @sellerVatRegistered.
  ///
  /// In en, this message translates to:
  /// **'VAT Registered'**
  String get sellerVatRegistered;

  /// No description provided for @sellerNotVatRegistered.
  ///
  /// In en, this message translates to:
  /// **'Not VAT Registered'**
  String get sellerNotVatRegistered;

  /// No description provided for @sellerVatNumber.
  ///
  /// In en, this message translates to:
  /// **'VAT Number'**
  String get sellerVatNumber;

  /// No description provided for @sellerVatNumberHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. FR44732829320'**
  String get sellerVatNumberHint;

  /// No description provided for @sellerDocsTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification Documents'**
  String get sellerDocsTitle;

  /// No description provided for @sellerDocsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Upload the required documents to verify your business. (PDF, JPG, PNG)'**
  String get sellerDocsSubtitle;

  /// No description provided for @sellerDocBusinessReg.
  ///
  /// In en, this message translates to:
  /// **'Business Registration Certificate'**
  String get sellerDocBusinessReg;

  /// No description provided for @sellerDocBusinessRegHint.
  ///
  /// In en, this message translates to:
  /// **'Company / Business registration proof'**
  String get sellerDocBusinessRegHint;

  /// No description provided for @sellerDocTax.
  ///
  /// In en, this message translates to:
  /// **'VAT / Tax Certificate'**
  String get sellerDocTax;

  /// No description provided for @sellerDocTaxHint.
  ///
  /// In en, this message translates to:
  /// **'VAT registration or tax document'**
  String get sellerDocTaxHint;

  /// No description provided for @sellerDocId.
  ///
  /// In en, this message translates to:
  /// **'Authorized Representative ID'**
  String get sellerDocId;

  /// No description provided for @sellerDocIdHint.
  ///
  /// In en, this message translates to:
  /// **'Owner\'s ID or authorized person ID'**
  String get sellerDocIdHint;

  /// No description provided for @sellerUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get sellerUpload;

  /// No description provided for @sellerUploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get sellerUploaded;

  /// No description provided for @sellerViewDocument.
  ///
  /// In en, this message translates to:
  /// **'View document'**
  String get sellerViewDocument;

  /// No description provided for @sellerDeleteDocument.
  ///
  /// In en, this message translates to:
  /// **'Delete document'**
  String get sellerDeleteDocument;

  /// No description provided for @sellerDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove this document? You can upload another one afterwards.'**
  String get sellerDeleteConfirm;

  /// No description provided for @sellerDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get sellerDelete;

  /// No description provided for @sellerCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get sellerCancel;

  /// No description provided for @sellerConfirmText.
  ///
  /// In en, this message translates to:
  /// **'I confirm that the information provided is accurate and complete, and I agree to the'**
  String get sellerConfirmText;

  /// No description provided for @sellerTermsLink.
  ///
  /// In en, this message translates to:
  /// **'Thriio Seller Terms and Conditions'**
  String get sellerTermsLink;

  /// No description provided for @sellerConfirmRequired.
  ///
  /// In en, this message translates to:
  /// **'Please confirm to continue.'**
  String get sellerConfirmRequired;

  /// No description provided for @sellerSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit for Verification'**
  String get sellerSubmit;

  /// No description provided for @sellerSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Application submitted. We\'ll let you know once it\'s reviewed.'**
  String get sellerSubmitted;

  /// No description provided for @sellerDocsFooter.
  ///
  /// In en, this message translates to:
  /// **'Your documents are stored privately and only used for verification.'**
  String get sellerDocsFooter;

  /// No description provided for @sellerFileInvalid.
  ///
  /// In en, this message translates to:
  /// **'Choose a PDF, JPG or PNG file.'**
  String get sellerFileInvalid;

  /// No description provided for @sellerFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This file is larger than 10 MB.'**
  String get sellerFileTooLarge;

  /// No description provided for @sellerDocumentsMissing.
  ///
  /// In en, this message translates to:
  /// **'Upload all three documents before submitting.'**
  String get sellerDocumentsMissing;

  /// No description provided for @sellerDocumentsRejected.
  ///
  /// In en, this message translates to:
  /// **'Upload a new copy of each refused document before submitting.'**
  String get sellerDocumentsRejected;

  /// No description provided for @sellerApplicationLocked.
  ///
  /// In en, this message translates to:
  /// **'Your application is being reviewed and can\'t be changed now.'**
  String get sellerApplicationLocked;

  /// No description provided for @sellerViewNeedsServer.
  ///
  /// In en, this message translates to:
  /// **'Documents can only be opened when the app is connected to the Thriio server.'**
  String get sellerViewNeedsServer;

  /// No description provided for @sellerStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification Status'**
  String get sellerStatusTitle;

  /// No description provided for @sellerStatusSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check your business verification progress and requirements.'**
  String get sellerStatusSubtitle;

  /// No description provided for @sellerApplicationId.
  ///
  /// In en, this message translates to:
  /// **'Application ID: {id}'**
  String sellerApplicationId(String id);

  /// No description provided for @sellerChipDraft.
  ///
  /// In en, this message translates to:
  /// **'Not submitted'**
  String get sellerChipDraft;

  /// No description provided for @sellerChipUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Under Review'**
  String get sellerChipUnderReview;

  /// No description provided for @sellerChipVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get sellerChipVerified;

  /// No description provided for @sellerChipRejected.
  ///
  /// In en, this message translates to:
  /// **'Action needed'**
  String get sellerChipRejected;

  /// No description provided for @sellerTimelineSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get sellerTimelineSubmitted;

  /// No description provided for @sellerTimelineReview.
  ///
  /// In en, this message translates to:
  /// **'Under Review'**
  String get sellerTimelineReview;

  /// No description provided for @sellerTimelineVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get sellerTimelineVerified;

  /// No description provided for @sellerTimelineInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get sellerTimelineInProgress;

  /// No description provided for @sellerBannerReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Application is Under Review'**
  String get sellerBannerReviewTitle;

  /// No description provided for @sellerBannerReviewBody.
  ///
  /// In en, this message translates to:
  /// **'Our team is reviewing your submitted business information and documents. We will notify you once the verification is complete.'**
  String get sellerBannerReviewBody;

  /// No description provided for @sellerBannerVerifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Business is Verified'**
  String get sellerBannerVerifiedTitle;

  /// No description provided for @sellerBannerVerifiedBody.
  ///
  /// In en, this message translates to:
  /// **'Congratulations! You can now start selling on Thriio.'**
  String get sellerBannerVerifiedBody;

  /// No description provided for @sellerBannerRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Application Needs Changes'**
  String get sellerBannerRejectedTitle;

  /// No description provided for @sellerBannerRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'Some information or documents could not be verified. Please update them and submit again.'**
  String get sellerBannerRejectedBody;

  /// No description provided for @sellerBannerDraftTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Application is Not Submitted Yet'**
  String get sellerBannerDraftTitle;

  /// No description provided for @sellerBannerDraftBody.
  ///
  /// In en, this message translates to:
  /// **'Add your registration details and documents, then submit them for verification.'**
  String get sellerBannerDraftBody;

  /// No description provided for @sellerUpdateApplication.
  ///
  /// In en, this message translates to:
  /// **'Update application'**
  String get sellerUpdateApplication;

  /// No description provided for @sellerSubmittedDocs.
  ///
  /// In en, this message translates to:
  /// **'Submitted Documents'**
  String get sellerSubmittedDocs;

  /// No description provided for @sellerDocPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get sellerDocPending;

  /// No description provided for @sellerDocApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get sellerDocApproved;

  /// No description provided for @sellerDocRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get sellerDocRejected;

  /// No description provided for @sellerBackHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get sellerBackHome;

  /// No description provided for @sellerNeedHelp.
  ///
  /// In en, this message translates to:
  /// **'Need assistance?'**
  String get sellerNeedHelp;

  /// No description provided for @sellerContactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact Thriio Support'**
  String get sellerContactSupport;

  /// No description provided for @sellerAccountVerification.
  ///
  /// In en, this message translates to:
  /// **'Seller verification'**
  String get sellerAccountVerification;

  /// No description provided for @sellerLoadError.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your seller application.'**
  String get sellerLoadError;

  /// No description provided for @sellerRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get sellerRetry;

  /// No description provided for @cartTitle.
  ///
  /// In en, this message translates to:
  /// **'Shopping Cart'**
  String get cartTitle;

  /// No description provided for @cartSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get cartSubtotal;

  /// No description provided for @cartPaymentLater.
  ///
  /// In en, this message translates to:
  /// **'Payment is not taken in the app yet: the seller will contact you to arrange it.'**
  String get cartPaymentLater;

  /// No description provided for @cartCheckout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get cartCheckout;

  /// No description provided for @cartEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get cartEmpty;

  /// No description provided for @cartBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse parts'**
  String get cartBrowse;

  /// No description provided for @cartDecrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease quantity'**
  String get cartDecrease;

  /// No description provided for @cartIncrease.
  ///
  /// In en, this message translates to:
  /// **'Increase quantity'**
  String get cartIncrease;

  /// No description provided for @cartRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from cart'**
  String get cartRemove;

  /// No description provided for @cartRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove this item?'**
  String get cartRemoveConfirm;

  /// No description provided for @cartRemoveAction.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get cartRemoveAction;

  /// No description provided for @cartQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity {count}'**
  String cartQuantity(int count);

  /// No description provided for @checkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkoutTitle;

  /// No description provided for @checkoutEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Your email'**
  String get checkoutEmailTitle;

  /// No description provided for @checkoutEmailSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send you a 4-digit code. Next time, the same email logs you back in with your addresses and orders.'**
  String get checkoutEmailSubtitle;

  /// No description provided for @checkoutContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get checkoutContinue;

  /// No description provided for @checkoutWorkshopTitle.
  ///
  /// In en, this message translates to:
  /// **'Buying for a workshop?'**
  String get checkoutWorkshopTitle;

  /// No description provided for @checkoutWorkshopBody.
  ///
  /// In en, this message translates to:
  /// **'Workshops register first, then log in with their workshop account.'**
  String get checkoutWorkshopBody;

  /// No description provided for @checkoutWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back! You\'re logged in.'**
  String get checkoutWelcomeBack;

  /// No description provided for @checkoutAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Delivery details'**
  String get checkoutAddressTitle;

  /// No description provided for @checkoutAddressSubtitleNew.
  ///
  /// In en, this message translates to:
  /// **'Where should we deliver? This creates your account for {email}.'**
  String checkoutAddressSubtitleNew(String email);

  /// No description provided for @checkoutAddressSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your addresses are saved for your next orders.'**
  String get checkoutAddressSubtitle;

  /// No description provided for @checkoutRecipient.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get checkoutRecipient;

  /// No description provided for @checkoutDeliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Delivery address'**
  String get checkoutDeliveryAddress;

  /// No description provided for @checkoutBillingSame.
  ///
  /// In en, this message translates to:
  /// **'Billing address is the same'**
  String get checkoutBillingSame;

  /// No description provided for @checkoutBillingAddress.
  ///
  /// In en, this message translates to:
  /// **'Billing address'**
  String get checkoutBillingAddress;

  /// No description provided for @checkoutSaveAddress.
  ///
  /// In en, this message translates to:
  /// **'Continue to review'**
  String get checkoutSaveAddress;

  /// No description provided for @checkoutAccountCreated.
  ///
  /// In en, this message translates to:
  /// **'Account created. You\'re logged in.'**
  String get checkoutAccountCreated;

  /// No description provided for @checkoutSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'Ordering as {name} ({email})'**
  String checkoutSignedInAs(String name, String email);

  /// No description provided for @checkoutItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get checkoutItems;

  /// No description provided for @checkoutTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get checkoutTotal;

  /// No description provided for @checkoutChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get checkoutChange;

  /// No description provided for @checkoutWorkshopAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Workshop addresses can be changed in Account > Workshop details.'**
  String get checkoutWorkshopAddressHint;

  /// No description provided for @checkoutPlaceOrder.
  ///
  /// In en, this message translates to:
  /// **'Place order'**
  String get checkoutPlaceOrder;

  /// No description provided for @checkoutOrderPlaced.
  ///
  /// In en, this message translates to:
  /// **'Order {number} placed. You\'ll find it in My Orders.'**
  String checkoutOrderPlaced(String number);

  /// No description provided for @checkoutPartUnavailable.
  ///
  /// In en, this message translates to:
  /// **'A part in your cart is no longer available.'**
  String get checkoutPartUnavailable;

  /// No description provided for @checkoutAddressRequired.
  ///
  /// In en, this message translates to:
  /// **'Add a delivery address first.'**
  String get checkoutAddressRequired;

  /// No description provided for @ordersGuest.
  ///
  /// In en, this message translates to:
  /// **'Log in to see your orders.'**
  String get ordersGuest;

  /// No description provided for @orderStatusPlaced.
  ///
  /// In en, this message translates to:
  /// **'Placed'**
  String get orderStatusPlaced;

  /// No description provided for @orderStatusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get orderStatusConfirmed;

  /// No description provided for @orderStatusShipped.
  ///
  /// In en, this message translates to:
  /// **'Shipped'**
  String get orderStatusShipped;

  /// No description provided for @orderStatusDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get orderStatusDelivered;

  /// No description provided for @orderStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get orderStatusCancelled;

  /// No description provided for @orderDeliverTo.
  ///
  /// In en, this message translates to:
  /// **'Deliver to: {address}'**
  String orderDeliverTo(String address);

  /// No description provided for @orderItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String orderItems(int count);

  /// Suffix after the label of an optional seller registration field.
  ///
  /// In en, this message translates to:
  /// **'(optional)'**
  String get sellerOptional;

  /// No description provided for @loginPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get loginPasswordTitle;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordHint;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordRequired;

  /// No description provided for @passwordShow.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get passwordShow;

  /// No description provided for @passwordHide.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get passwordHide;

  /// No description provided for @loginWithPassword.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get loginWithPassword;

  /// No description provided for @loginUseCodeInstead.
  ///
  /// In en, this message translates to:
  /// **'Email me a code instead'**
  String get loginUseCodeInstead;

  /// No description provided for @forgotPasswordLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPasswordLink;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong password. Try again, or use Forgot password.'**
  String get invalidCredentials;

  /// No description provided for @wrongCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Your current password is wrong.'**
  String get wrongCurrentPassword;

  /// No description provided for @forgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotTitle;

  /// No description provided for @forgotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'No worries! Enter your email address and we\'ll send you a code to reset your password.'**
  String get forgotSubtitle;

  /// No description provided for @forgotEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your registered email address'**
  String get forgotEmailHint;

  /// No description provided for @forgotSend.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Code'**
  String get forgotSend;

  /// No description provided for @forgotInfo.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a 4-digit reset code to your email. Please check your inbox (and spam folder).'**
  String get forgotInfo;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to Log In'**
  String get backToLogin;

  /// No description provided for @resetCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the reset code'**
  String get resetCodeTitle;

  /// No description provided for @createPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Create New Password'**
  String get createPasswordTitle;

  /// No description provided for @createPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set a strong new password for your account.'**
  String get createPasswordSubtitle;

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePasswordTitle;

  /// No description provided for @currentPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get currentPasswordLabel;

  /// No description provided for @currentPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password'**
  String get currentPasswordHint;

  /// No description provided for @newPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPasswordLabel;

  /// No description provided for @newPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter new password'**
  String get newPasswordHint;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordLabel;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter new password'**
  String get confirmPasswordHint;

  /// No description provided for @passwordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords don\'t match'**
  String get passwordsDontMatch;

  /// No description provided for @passwordTooWeak.
  ///
  /// In en, this message translates to:
  /// **'Meet every rule below'**
  String get passwordTooWeak;

  /// No description provided for @passwordStrength.
  ///
  /// In en, this message translates to:
  /// **'Password Strength:'**
  String get passwordStrength;

  /// No description provided for @passwordStrengthWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get passwordStrengthWeak;

  /// No description provided for @passwordStrengthFair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get passwordStrengthFair;

  /// No description provided for @passwordStrengthGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get passwordStrengthGood;

  /// No description provided for @passwordStrengthStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get passwordStrengthStrong;

  /// No description provided for @passwordRuleLength.
  ///
  /// In en, this message translates to:
  /// **'8+ characters'**
  String get passwordRuleLength;

  /// No description provided for @passwordRuleUpper.
  ///
  /// In en, this message translates to:
  /// **'Uppercase letter (A–Z)'**
  String get passwordRuleUpper;

  /// No description provided for @passwordRuleLower.
  ///
  /// In en, this message translates to:
  /// **'Lowercase letter (a–z)'**
  String get passwordRuleLower;

  /// No description provided for @passwordRuleNumber.
  ///
  /// In en, this message translates to:
  /// **'Number (0–9)'**
  String get passwordRuleNumber;

  /// No description provided for @passwordRuleSpecial.
  ///
  /// In en, this message translates to:
  /// **'Special character (!@#\$%^)'**
  String get passwordRuleSpecial;

  /// No description provided for @updatePassword.
  ///
  /// In en, this message translates to:
  /// **'Update Password'**
  String get updatePassword;

  /// No description provided for @passwordCreated.
  ///
  /// In en, this message translates to:
  /// **'Password created. You can now log in with it.'**
  String get passwordCreated;

  /// No description provided for @passwordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Password updated'**
  String get passwordUpdated;

  /// No description provided for @passwordResetDone.
  ///
  /// In en, this message translates to:
  /// **'Password reset. You\'re logged in.'**
  String get passwordResetDone;

  /// No description provided for @manageCreatePassword.
  ///
  /// In en, this message translates to:
  /// **'Create password'**
  String get manageCreatePassword;

  /// No description provided for @manageCreatePasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in with your email and a password'**
  String get manageCreatePasswordSubtitle;

  /// No description provided for @manageChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get manageChangePassword;

  /// No description provided for @manageChangePasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Needs your current password'**
  String get manageChangePasswordSubtitle;

  /// No description provided for @manageForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get manageForgotPassword;

  /// No description provided for @manageForgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Reset it with a code sent to your email'**
  String get manageForgotPasswordSubtitle;

  /// No description provided for @streetNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Street number'**
  String get streetNumberLabel;

  /// No description provided for @streetNumberHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 12'**
  String get streetNumberHint;

  /// No description provided for @streetNumberInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number, e.g. 12 or 12 bis'**
  String get streetNumberInvalid;

  /// No description provided for @postalCodeCityMismatch.
  ///
  /// In en, this message translates to:
  /// **'This postal code doesn\'t match the city'**
  String get postalCodeCityMismatch;

  /// No description provided for @vatRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the VAT number'**
  String get vatRequired;

  /// No description provided for @vatInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid VAT number, e.g. FR44732829320'**
  String get vatInvalid;

  /// No description provided for @phoneInvalidCountry.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number ({country}, {code}), e.g. {example}'**
  String phoneInvalidCountry(String country, String code, String example);

  /// No description provided for @phoneCountryCode.
  ///
  /// In en, this message translates to:
  /// **'Country code'**
  String get phoneCountryCode;

  /// No description provided for @phoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a phone number'**
  String get phoneRequired;

  /// No description provided for @passwordTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong passwords. Wait 15 minutes, or reset your password.'**
  String get passwordTooManyAttempts;

  /// No description provided for @accountPasswordSection.
  ///
  /// In en, this message translates to:
  /// **'Password & login'**
  String get accountPasswordSection;

  /// No description provided for @accountRegistrationLocked.
  ///
  /// In en, this message translates to:
  /// **'The SIRET / company number and VAT number are verified at registration and can\'t be changed. If they are wrong, contact support.'**
  String get accountRegistrationLocked;

  /// No description provided for @resetVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get resetVerifyTitle;

  /// No description provided for @resetVerifySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 4-digit code we sent you. You\'ll choose your new password next.'**
  String get resetVerifySubtitle;

  /// No description provided for @resetVerifyButton.
  ///
  /// In en, this message translates to:
  /// **'Verify Code'**
  String get resetVerifyButton;

  /// No description provided for @authorizedIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Authorized person ID'**
  String get authorizedIdLabel;

  /// No description provided for @authorizedIdHint.
  ///
  /// In en, this message translates to:
  /// **'ID card or passport of the owner or an authorized person. PDF, JPG or PNG, max 10 MB.'**
  String get authorizedIdHint;

  /// No description provided for @authorizedIdUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get authorizedIdUpload;

  /// No description provided for @authorizedIdReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get authorizedIdReplace;

  /// No description provided for @authorizedIdMissing.
  ///
  /// In en, this message translates to:
  /// **'Upload the ID of the owner or an authorized person.'**
  String get authorizedIdMissing;

  /// No description provided for @authorizedIdRequired.
  ///
  /// In en, this message translates to:
  /// **'The authorized person ID is required. Upload it and try again.'**
  String get authorizedIdRequired;

  /// No description provided for @authorizedIdUploaded.
  ///
  /// In en, this message translates to:
  /// **'ID uploaded'**
  String get authorizedIdUploaded;

  /// No description provided for @authorizedIdSaved.
  ///
  /// In en, this message translates to:
  /// **'Your ID has been updated.'**
  String get authorizedIdSaved;

  /// No description provided for @authorizedIdAddLater.
  ///
  /// In en, this message translates to:
  /// **'No ID on file yet. Upload it so we can verify your workshop.'**
  String get authorizedIdAddLater;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @categoriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Browse by automotive part categories'**
  String get categoriesSubtitle;

  /// No description provided for @categoriesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search category, part or brand...'**
  String get categoriesSearchHint;

  /// No description provided for @categoriesNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No category matches “{query}”. Search all parts instead.'**
  String categoriesNoMatch(String query);

  /// No description provided for @categoriesSearchAll.
  ///
  /// In en, this message translates to:
  /// **'Search all parts'**
  String get categoriesSearchAll;

  /// Number of parts in a category, already formatted (1,240).
  ///
  /// In en, this message translates to:
  /// **'{count}+ items'**
  String categoryItemCount(String count);

  /// No description provided for @categoryCooling.
  ///
  /// In en, this message translates to:
  /// **'Cooling System'**
  String get categoryCooling;

  /// No description provided for @categoryTransmission.
  ///
  /// In en, this message translates to:
  /// **'Transmission'**
  String get categoryTransmission;

  /// No description provided for @categoryExhaust.
  ///
  /// In en, this message translates to:
  /// **'Exhaust System'**
  String get categoryExhaust;

  /// No description provided for @categoryInterior.
  ///
  /// In en, this message translates to:
  /// **'Interior Parts'**
  String get categoryInterior;

  /// No description provided for @categoryAccessories.
  ///
  /// In en, this message translates to:
  /// **'Accessories'**
  String get categoryAccessories;

  /// No description provided for @categoryOilsFluids.
  ///
  /// In en, this message translates to:
  /// **'Oils & Fluids'**
  String get categoryOilsFluids;

  /// No description provided for @categoryAcHeating.
  ///
  /// In en, this message translates to:
  /// **'AC & Heating'**
  String get categoryAcHeating;

  /// No description provided for @categoryAll.
  ///
  /// In en, this message translates to:
  /// **'All Categories'**
  String get categoryAll;

  /// No description provided for @categoryAllSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View everything'**
  String get categoryAllSubtitle;

  /// No description provided for @cartView.
  ///
  /// In en, this message translates to:
  /// **'View cart'**
  String get cartView;

  /// No description provided for @cartGuestNote.
  ///
  /// In en, this message translates to:
  /// **'Your cart is kept on this phone. At checkout you sign in with your email, and it stays in your cart.'**
  String get cartGuestNote;

  /// No description provided for @partSaved.
  ///
  /// In en, this message translates to:
  /// **'{name} saved to favourites'**
  String partSaved(String name);

  /// No description provided for @partUnsaved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed from favourites'**
  String partUnsaved(String name);

  /// No description provided for @savedPartsView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get savedPartsView;

  /// No description provided for @savedPartsNote.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone. They stay when you sign in.'**
  String get savedPartsNote;

  /// No description provided for @savedPartsInCart.
  ///
  /// In en, this message translates to:
  /// **'In cart'**
  String get savedPartsInCart;

  /// No description provided for @passwordMissingTag.
  ///
  /// In en, this message translates to:
  /// **'Add your password'**
  String get passwordMissingTag;

  /// No description provided for @passwordRecommendedTag.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get passwordRecommendedTag;

  /// No description provided for @passwordAddAction.
  ///
  /// In en, this message translates to:
  /// **'Add password'**
  String get passwordAddAction;

  /// No description provided for @logoutNoPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t added a password yet. To log back in, we\'ll email you a 4-digit code. Add a password now to log in faster next time.'**
  String get logoutNoPasswordBody;

  /// No description provided for @vehicleTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Selection'**
  String get vehicleTitle;

  /// No description provided for @vehicleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select your vehicle details to find the right and compatible parts'**
  String get vehicleSubtitle;

  /// No description provided for @vehicleMake.
  ///
  /// In en, this message translates to:
  /// **'Make (Brand)'**
  String get vehicleMake;

  /// No description provided for @vehicleModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get vehicleModel;

  /// No description provided for @vehicleYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get vehicleYear;

  /// No description provided for @vehicleEngine.
  ///
  /// In en, this message translates to:
  /// **'Engine'**
  String get vehicleEngine;

  /// No description provided for @vehicleVariant.
  ///
  /// In en, this message translates to:
  /// **'Variant'**
  String get vehicleVariant;

  /// No description provided for @vehicleSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get vehicleSelect;

  /// No description provided for @vehicleChooseAbove.
  ///
  /// In en, this message translates to:
  /// **'Choose the one above first'**
  String get vehicleChooseAbove;

  /// No description provided for @vehicleSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected Vehicle'**
  String get vehicleSelected;

  /// No description provided for @vehicleFindParts.
  ///
  /// In en, this message translates to:
  /// **'Find Compatible Parts'**
  String get vehicleFindParts;

  /// No description provided for @vehicleSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Saved Vehicles'**
  String get vehicleSavedTitle;

  /// No description provided for @vehicleManage.
  ///
  /// In en, this message translates to:
  /// **'Manage Vehicles'**
  String get vehicleManage;

  /// No description provided for @vehicleSavedEmpty.
  ///
  /// In en, this message translates to:
  /// **'Vehicles you choose are saved here for next time.'**
  String get vehicleSavedEmpty;

  /// No description provided for @vehicleMain.
  ///
  /// In en, this message translates to:
  /// **'Main vehicle'**
  String get vehicleMain;

  /// No description provided for @vehicleRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove vehicle'**
  String get vehicleRemove;

  /// No description provided for @vehicleAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a vehicle'**
  String get vehicleAdd;

  /// No description provided for @vehicleChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get vehicleChange;

  /// No description provided for @vehicleTapToUse.
  ///
  /// In en, this message translates to:
  /// **'Tap a vehicle to show parts for it.'**
  String get vehicleTapToUse;

  /// No description provided for @vehicleFuelPetrol.
  ///
  /// In en, this message translates to:
  /// **'Petrol'**
  String get vehicleFuelPetrol;

  /// No description provided for @vehicleFuelDiesel.
  ///
  /// In en, this message translates to:
  /// **'Diesel'**
  String get vehicleFuelDiesel;

  /// No description provided for @vehicleFuelHybrid.
  ///
  /// In en, this message translates to:
  /// **'Hybrid'**
  String get vehicleFuelHybrid;

  /// No description provided for @passwordPromptShort.
  ///
  /// In en, this message translates to:
  /// **'Add a password to log in faster'**
  String get passwordPromptShort;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Right Parts. Smarter Connections.'**
  String get appTagline;

  /// No description provided for @welcomeTaglineLine1.
  ///
  /// In en, this message translates to:
  /// **'Right Parts.'**
  String get welcomeTaglineLine1;

  /// No description provided for @welcomeTaglineLine2.
  ///
  /// In en, this message translates to:
  /// **'Smarter Connections.'**
  String get welcomeTaglineLine2;

  /// No description provided for @welcomeDescription.
  ///
  /// In en, this message translates to:
  /// **'Find quality automotive parts, sell with confidence, and connect with trusted experts.'**
  String get welcomeDescription;

  /// No description provided for @welcomeCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an Account'**
  String get welcomeCreateAccount;

  /// No description provided for @welcomeHeroImageLabel.
  ///
  /// In en, this message translates to:
  /// **'Automotive parts and a blue vehicle'**
  String get welcomeHeroImageLabel;

  /// No description provided for @onboardingIdentifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Identify Parts with AI'**
  String get onboardingIdentifyTitle;

  /// No description provided for @onboardingIdentifyDescription.
  ///
  /// In en, this message translates to:
  /// **'Take a photo, let our AI identify the part, check compatibility and get a price estimate.'**
  String get onboardingIdentifyDescription;

  /// No description provided for @onboardingIdentifyImageLabel.
  ///
  /// In en, this message translates to:
  /// **'AI scanning and identifying a vehicle alternator'**
  String get onboardingIdentifyImageLabel;

  /// No description provided for @onboardingFindTitle.
  ///
  /// In en, this message translates to:
  /// **'Find the Right Parts'**
  String get onboardingFindTitle;

  /// No description provided for @onboardingFindDescription.
  ///
  /// In en, this message translates to:
  /// **'Search from a wide range of quality parts from verified sellers and garages.'**
  String get onboardingFindDescription;

  /// No description provided for @onboardingSellTitle.
  ///
  /// In en, this message translates to:
  /// **'Sell with Confidence'**
  String get onboardingSellTitle;

  /// No description provided for @onboardingSellDescription.
  ///
  /// In en, this message translates to:
  /// **'List your spare parts, manage your inventory and reach more buyers easily.'**
  String get onboardingSellDescription;

  /// No description provided for @onboardingSellImageLabel.
  ///
  /// In en, this message translates to:
  /// **'Automotive seller standing outside a garage'**
  String get onboardingSellImageLabel;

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

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get onboardingGetStarted;

  /// No description provided for @onboardingPageLabel.
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {total}'**
  String onboardingPageLabel(int current, int total);

  /// No description provided for @onboardingVerifiedSeller.
  ///
  /// In en, this message translates to:
  /// **'Verified Seller'**
  String get onboardingVerifiedSeller;

  /// No description provided for @onboardingSampleProduct.
  ///
  /// In en, this message translates to:
  /// **'Alternator Assembly'**
  String get onboardingSampleProduct;

  /// No description provided for @onboardingAddToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to Cart'**
  String get onboardingAddToCart;

  /// No description provided for @placeholderRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'My Part Requests'**
  String get placeholderRequestsTitle;

  /// No description provided for @placeholderRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'Create an Account'**
  String get placeholderRegisterTitle;

  /// No description provided for @placeholderBody.
  ///
  /// In en, this message translates to:
  /// **'This screen will be developed in the next stage.'**
  String get placeholderBody;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHome;

  /// No description provided for @routeNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get routeNotFound;

  /// No description provided for @routeGoHome.
  ///
  /// In en, this message translates to:
  /// **'Go to Home'**
  String get routeGoHome;

  /// No description provided for @languageSelectTooltip.
  ///
  /// In en, this message translates to:
  /// **'Select language'**
  String get languageSelectTooltip;

  /// No description provided for @appLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get appLoading;

  /// No description provided for @vehicleEditing.
  ///
  /// In en, this message translates to:
  /// **'Editing {name}'**
  String vehicleEditing(String name);

  /// No description provided for @vehicleCancelEdit.
  ///
  /// In en, this message translates to:
  /// **'Cancel editing'**
  String get vehicleCancelEdit;

  /// No description provided for @vehicleSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get vehicleSaveChanges;

  /// No description provided for @vehicleUpdated.
  ///
  /// In en, this message translates to:
  /// **'Vehicle updated'**
  String get vehicleUpdated;

  /// No description provided for @vehicleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit vehicle'**
  String get vehicleEdit;

  /// No description provided for @vehicleTapToEdit.
  ///
  /// In en, this message translates to:
  /// **'Tap to edit this vehicle'**
  String get vehicleTapToEdit;

  /// No description provided for @myVehiclesTitle.
  ///
  /// In en, this message translates to:
  /// **'My Vehicles'**
  String get myVehiclesTitle;

  /// No description provided for @myVehiclesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your saved vehicles for quick and accurate part search'**
  String get myVehiclesSubtitle;

  /// No description provided for @myVehiclesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add New Vehicle'**
  String get myVehiclesAdd;

  /// No description provided for @myVehiclesDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get myVehiclesDefault;

  /// No description provided for @myVehiclesSearch.
  ///
  /// In en, this message translates to:
  /// **'Compatible Search'**
  String get myVehiclesSearch;

  /// No description provided for @myVehiclesSetDefault.
  ///
  /// In en, this message translates to:
  /// **'Set as default'**
  String get myVehiclesSetDefault;

  /// No description provided for @myVehiclesOptions.
  ///
  /// In en, this message translates to:
  /// **'Vehicle options'**
  String get myVehiclesOptions;

  /// No description provided for @myVehiclesRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove this saved vehicle?'**
  String get myVehiclesRemoveConfirm;

  /// No description provided for @myVehiclesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved vehicles yet. Add a vehicle to get started.'**
  String get myVehiclesEmpty;

  /// No description provided for @myVehiclesWhyTitle.
  ///
  /// In en, this message translates to:
  /// **'Why add your vehicle?'**
  String get myVehiclesWhyTitle;

  /// No description provided for @myVehiclesWhyBody.
  ///
  /// In en, this message translates to:
  /// **'Get accurate and compatible parts, faster search results and better recommendations.'**
  String get myVehiclesWhyBody;

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search Parts'**
  String get searchTitle;

  /// No description provided for @searchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Type a part, your vehicle or an OEM number: one search understands all three'**
  String get searchSubtitle;

  /// No description provided for @searchOemHelp.
  ///
  /// In en, this message translates to:
  /// **'The OEM number identifies the exact part. It is on the original part, or a dealer can find it from your VIN (field E of the registration certificate).'**
  String get searchOemHelp;

  /// No description provided for @searchClearText.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get searchClearText;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Part, vehicle or OEM number'**
  String get searchHint;

  /// No description provided for @searchRecentOem.
  ///
  /// In en, this message translates to:
  /// **'OEM number'**
  String get searchRecentOem;

  /// No description provided for @searchRecentWords.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchRecentWords;

  /// No description provided for @searchResultsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No parts} =1{1 part} other{{count} parts}}'**
  String searchResultsCount(int count);

  /// No description provided for @searchUnderstoodVehicle.
  ///
  /// In en, this message translates to:
  /// **'For {vehicle}'**
  String searchUnderstoodVehicle(String vehicle);

  /// No description provided for @searchUnderstoodYear.
  ///
  /// In en, this message translates to:
  /// **'Year {year}'**
  String searchUnderstoodYear(String year);

  /// No description provided for @searchRelaxed.
  ///
  /// In en, this message translates to:
  /// **'No part matches every word. These match some of them.'**
  String get searchRelaxed;

  /// No description provided for @searchNoResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No parts found'**
  String get searchNoResultsTitle;

  /// No description provided for @searchNoResultsBody.
  ///
  /// In en, this message translates to:
  /// **'Check the spelling, use fewer words, or search with the OEM number.'**
  String get searchNoResultsBody;

  /// No description provided for @searchNoResultsVehicle.
  ///
  /// In en, this message translates to:
  /// **'No parts are listed for {vehicle} yet. Try a search without the vehicle.'**
  String searchNoResultsVehicle(String vehicle);

  /// No description provided for @searchErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Search is unavailable'**
  String get searchErrorTitle;

  /// No description provided for @searchErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get searchErrorBody;

  /// No description provided for @searchRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get searchRetry;

  /// No description provided for @searchEditQuery.
  ///
  /// In en, this message translates to:
  /// **'Edit search'**
  String get searchEditQuery;

  /// No description provided for @searchResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get searchResultsTitle;

  /// No description provided for @searchExamplesTitle.
  ///
  /// In en, this message translates to:
  /// **'Search Examples'**
  String get searchExamplesTitle;

  /// No description provided for @searchExamplesHint.
  ///
  /// In en, this message translates to:
  /// **'Try these searches'**
  String get searchExamplesHint;

  /// No description provided for @searchExampleAlternator.
  ///
  /// In en, this message translates to:
  /// **'alternator for Toyota Corolla'**
  String get searchExampleAlternator;

  /// No description provided for @searchExampleOil.
  ///
  /// In en, this message translates to:
  /// **'engine oil 5W-30'**
  String get searchExampleOil;

  /// No description provided for @searchExampleOem.
  ///
  /// In en, this message translates to:
  /// **'OEM {number}'**
  String searchExampleOem(String number);

  /// No description provided for @searchExampleBumper.
  ///
  /// In en, this message translates to:
  /// **'front bumper Corolla 2018'**
  String get searchExampleBumper;

  /// No description provided for @searchExampleAirFilter.
  ///
  /// In en, this message translates to:
  /// **'air filter for Honda Vezel'**
  String get searchExampleAirFilter;

  /// No description provided for @searchRecentTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent Searches'**
  String get searchRecentTitle;

  /// No description provided for @searchClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get searchClearAll;

  /// No description provided for @searchRecentEmpty.
  ///
  /// In en, this message translates to:
  /// **'No recent searches yet. Your searches will appear here.'**
  String get searchRecentEmpty;

  /// No description provided for @searchRemoveRecent.
  ///
  /// In en, this message translates to:
  /// **'Remove this search'**
  String get searchRemoveRecent;

  /// No description provided for @searchRecentParts.
  ///
  /// In en, this message translates to:
  /// **'Parts • {kind}'**
  String searchRecentParts(String kind);

  /// No description provided for @searchKindAlternator.
  ///
  /// In en, this message translates to:
  /// **'Alternator'**
  String get searchKindAlternator;

  /// No description provided for @searchKindOilFilter.
  ///
  /// In en, this message translates to:
  /// **'Oil Filter'**
  String get searchKindOilFilter;

  /// No description provided for @searchKindLighting.
  ///
  /// In en, this message translates to:
  /// **'Lighting'**
  String get searchKindLighting;

  /// No description provided for @searchKindIgnition.
  ///
  /// In en, this message translates to:
  /// **'Ignition'**
  String get searchKindIgnition;

  /// No description provided for @resultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Search Results'**
  String get resultsTitle;

  /// No description provided for @resultsMatching.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No parts for “{query}”} =1{1 matching part for “{query}”} other{{count} matching parts for “{query}”}}'**
  String resultsMatching(int count, String query);

  /// No description provided for @resultsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Result} other{{count} Results}}'**
  String resultsCount(int count);

  /// No description provided for @resultsVehicleMatched.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Matched'**
  String get resultsVehicleMatched;

  /// No description provided for @resultsVehicleAllParts.
  ///
  /// In en, this message translates to:
  /// **'All parts shown'**
  String get resultsVehicleAllParts;

  /// No description provided for @resultsChangeVehicle.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get resultsChangeVehicle;

  /// No description provided for @resultsNoVehicleTitle.
  ///
  /// In en, this message translates to:
  /// **'Which vehicle is it for?'**
  String get resultsNoVehicleTitle;

  /// No description provided for @resultsNoVehicleBody.
  ///
  /// In en, this message translates to:
  /// **'Add it to see the parts that fit.'**
  String get resultsNoVehicleBody;

  /// No description provided for @resultsAddVehicle.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get resultsAddVehicle;

  /// No description provided for @resultsFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get resultsFilter;

  /// No description provided for @resultsFilterActive.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Filter, 1 active} other{Filter, {count} active}}'**
  String resultsFilterActive(int count);

  /// No description provided for @resultsSortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get resultsSortBy;

  /// No description provided for @resultsSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get resultsSortNewest;

  /// No description provided for @resultsSortPriceLow.
  ///
  /// In en, this message translates to:
  /// **'Price: low to high'**
  String get resultsSortPriceLow;

  /// No description provided for @resultsSortPriceHigh.
  ///
  /// In en, this message translates to:
  /// **'Price: high to low'**
  String get resultsSortPriceHigh;

  /// No description provided for @resultsFits.
  ///
  /// In en, this message translates to:
  /// **'Fits your vehicle'**
  String get resultsFits;

  /// No description provided for @resultsCheckFit.
  ///
  /// In en, this message translates to:
  /// **'Check fitment'**
  String get resultsCheckFit;

  /// No description provided for @resultsOem.
  ///
  /// In en, this message translates to:
  /// **'OEM {number}'**
  String resultsOem(String number);

  /// No description provided for @resultsVerifiedSeller.
  ///
  /// In en, this message translates to:
  /// **'Verified seller'**
  String get resultsVerifiedSeller;

  /// No description provided for @resultsPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get resultsPrevious;

  /// No description provided for @resultsNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get resultsNext;

  /// No description provided for @resultsPage.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String resultsPage(int page);

  /// No description provided for @resultsNoneFiltered.
  ///
  /// In en, this message translates to:
  /// **'No part matches these filters.'**
  String get resultsNoneFiltered;

  /// No description provided for @resultsClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get resultsClearFilters;

  /// No description provided for @resultsShowAllParts.
  ///
  /// In en, this message translates to:
  /// **'Show all parts'**
  String get resultsShowAllParts;

  /// No description provided for @filterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter Results'**
  String get filterTitle;

  /// No description provided for @filterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Narrow down results to find the right part'**
  String get filterSubtitle;

  /// No description provided for @filterPrice.
  ///
  /// In en, this message translates to:
  /// **'Price Range'**
  String get filterPrice;

  /// No description provided for @filterMinimum.
  ///
  /// In en, this message translates to:
  /// **'Minimum'**
  String get filterMinimum;

  /// No description provided for @filterMaximum.
  ///
  /// In en, this message translates to:
  /// **'Maximum'**
  String get filterMaximum;

  /// No description provided for @filterCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get filterCondition;

  /// No description provided for @filterCompatibility.
  ///
  /// In en, this message translates to:
  /// **'Compatibility'**
  String get filterCompatibility;

  /// No description provided for @filterSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get filterSelected;

  /// No description provided for @filterOnlyFitting.
  ///
  /// In en, this message translates to:
  /// **'Show only compatible parts ({count})'**
  String filterOnlyFitting(int count);

  /// No description provided for @filterAllParts.
  ///
  /// In en, this message translates to:
  /// **'Show all parts ({count})'**
  String filterAllParts(int count);

  /// No description provided for @filterNoVehicle.
  ///
  /// In en, this message translates to:
  /// **'Add a vehicle to see only the parts that fit it.'**
  String get filterNoVehicle;

  /// No description provided for @filterOther.
  ///
  /// In en, this message translates to:
  /// **'Other Filters'**
  String get filterOther;

  /// No description provided for @filterPartType.
  ///
  /// In en, this message translates to:
  /// **'Part Type'**
  String get filterPartType;

  /// No description provided for @filterAllTypes.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get filterAllTypes;

  /// No description provided for @filterClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get filterClearAll;

  /// No description provided for @filterApply.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No results} other{Apply Filters ({count})}}'**
  String filterApply(int count);

  /// No description provided for @resultsInStock.
  ///
  /// In en, this message translates to:
  /// **'In Stock'**
  String get resultsInStock;

  /// No description provided for @resultsDeliveryRange.
  ///
  /// In en, this message translates to:
  /// **'{min}–{max} days'**
  String resultsDeliveryRange(int min, int max);

  /// No description provided for @resultsDeliveryDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day} other{{days} days}}'**
  String resultsDeliveryDays(int days);

  /// No description provided for @filterBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get filterBrand;

  /// No description provided for @filterAllBrands.
  ///
  /// In en, this message translates to:
  /// **'All Brands'**
  String get filterAllBrands;

  /// No description provided for @partBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get partBrand;

  /// No description provided for @partDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get partDelivery;

  /// No description provided for @partDeliveryNote.
  ///
  /// In en, this message translates to:
  /// **'Working days after the order, as given by the seller.'**
  String get partDeliveryNote;

  /// No description provided for @resultsSortRelevance.
  ///
  /// In en, this message translates to:
  /// **'Relevance'**
  String get resultsSortRelevance;

  /// No description provided for @sellerRatingLabel.
  ///
  /// In en, this message translates to:
  /// **'Rated {rating} out of 5, {count, plural, =1{1 review} other{{count} reviews}}'**
  String sellerRatingLabel(String rating, int count);

  /// No description provided for @reviewStars.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 star} other{{count} stars}}'**
  String reviewStars(int count);

  /// No description provided for @reviewRateSeller.
  ///
  /// In en, this message translates to:
  /// **'Rate the seller'**
  String get reviewRateSeller;

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'How was {seller}?'**
  String reviewTitle(String seller);

  /// No description provided for @reviewCommentHint.
  ///
  /// In en, this message translates to:
  /// **'A few words for other buyers (optional)'**
  String get reviewCommentHint;

  /// No description provided for @reviewSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get reviewSend;

  /// No description provided for @reviewFailed.
  ///
  /// In en, this message translates to:
  /// **'Your rating wasn\'t sent. Try again.'**
  String get reviewFailed;

  /// No description provided for @reviewYours.
  ///
  /// In en, this message translates to:
  /// **'Your rating'**
  String get reviewYours;

  /// No description provided for @orderSoldBy.
  ///
  /// In en, this message translates to:
  /// **'Sold by {seller}'**
  String orderSoldBy(String seller);

  /// No description provided for @sellerNavDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get sellerNavDashboard;

  /// No description provided for @sellerNavListings.
  ///
  /// In en, this message translates to:
  /// **'Listings'**
  String get sellerNavListings;

  /// No description provided for @sellerNavAddPart.
  ///
  /// In en, this message translates to:
  /// **'Add part'**
  String get sellerNavAddPart;

  /// No description provided for @sellerListingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage all your listed parts, check status, update or remove them.'**
  String get sellerListingsSubtitle;

  /// No description provided for @sellerListingsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get sellerListingsFilterAll;

  /// No description provided for @sellerListingsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No listings yet'**
  String get sellerListingsEmpty;

  /// No description provided for @sellerListingsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first part: a title, a few photos, the price and the vehicles it fits.'**
  String get sellerListingsEmptyBody;

  /// No description provided for @sellerListingsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Your listings couldn\'t be loaded.'**
  String get sellerListingsLoadFailed;

  /// No description provided for @sellerListingsNoPrice.
  ///
  /// In en, this message translates to:
  /// **'No price yet'**
  String get sellerListingsNoPrice;

  /// No description provided for @sellerListingsReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to publish'**
  String get sellerListingsReady;

  /// No description provided for @sellerListingsToFinish.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 thing to finish} other{{count} things to finish}}'**
  String sellerListingsToFinish(int count);

  /// No description provided for @aiStepPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get aiStepPhotos;

  /// No description provided for @aiStepAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Analysis'**
  String get aiStepAnalysis;

  /// No description provided for @aiStepReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get aiStepReview;

  /// No description provided for @aiStepPackaging.
  ///
  /// In en, this message translates to:
  /// **'Packaging'**
  String get aiStepPackaging;

  /// No description provided for @aiStepPublish.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get aiStepPublish;

  /// No description provided for @aiStepLabel.
  ///
  /// In en, this message translates to:
  /// **'Step {number} of {total}: {name}'**
  String aiStepLabel(int number, int total, String name);

  /// No description provided for @aiAnalysisCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel Analysis'**
  String get aiAnalysisCancel;

  /// No description provided for @aiAnalysisPhotos.
  ///
  /// In en, this message translates to:
  /// **'Your photos ({count})'**
  String aiAnalysisPhotos(int count);

  /// No description provided for @aiFilledTitle.
  ///
  /// In en, this message translates to:
  /// **'{filled} of {total} details filled in by AI'**
  String aiFilledTitle(int filled, int total);

  /// No description provided for @aiFilledBody.
  ///
  /// In en, this message translates to:
  /// **'Tap any field below to change it.'**
  String get aiFilledBody;

  /// No description provided for @aiResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Go back to the AI details?'**
  String get aiResetTitle;

  /// No description provided for @aiResetBody.
  ///
  /// In en, this message translates to:
  /// **'This replaces your changes to the name, brand, OEM number, category, condition and description. Your price, quantity, storage location, photos and vehicles stay.'**
  String get aiResetBody;

  /// No description provided for @aiResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get aiResetConfirm;

  /// No description provided for @aiAnalysisTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Analysis in Progress'**
  String get aiAnalysisTitle;

  /// No description provided for @aiAnalysisBody.
  ///
  /// In en, this message translates to:
  /// **'Our AI is analyzing your part details and images in the background.'**
  String get aiAnalysisBody;

  /// No description provided for @aiAnalysisAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'Analyzing...'**
  String get aiAnalysisAnalyzing;

  /// No description provided for @aiAnalysisStepImages.
  ///
  /// In en, this message translates to:
  /// **'Processing images'**
  String get aiAnalysisStepImages;

  /// No description provided for @aiAnalysisStepIdentify.
  ///
  /// In en, this message translates to:
  /// **'Identifying the part'**
  String get aiAnalysisStepIdentify;

  /// No description provided for @aiAnalysisStepIdentified.
  ///
  /// In en, this message translates to:
  /// **'Identifying the part ({part})'**
  String aiAnalysisStepIdentified(String part);

  /// No description provided for @aiAnalysisStepQuality.
  ///
  /// In en, this message translates to:
  /// **'Checking image quality'**
  String get aiAnalysisStepQuality;

  /// No description provided for @aiAnalysisStepDetails.
  ///
  /// In en, this message translates to:
  /// **'Verifying part details'**
  String get aiAnalysisStepDetails;

  /// No description provided for @aiAnalysisStepCatalogue.
  ///
  /// In en, this message translates to:
  /// **'Matching with catalog'**
  String get aiAnalysisStepCatalogue;

  /// No description provided for @aiAnalysisDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get aiAnalysisDone;

  /// No description provided for @aiAnalysisRunning.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get aiAnalysisRunning;

  /// No description provided for @aiAnalysisWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get aiAnalysisWaiting;

  /// No description provided for @aiAnalysisWaitTitle.
  ///
  /// In en, this message translates to:
  /// **'Please Wait'**
  String get aiAnalysisWaitTitle;

  /// No description provided for @aiAnalysisWaitBody.
  ///
  /// In en, this message translates to:
  /// **'This usually takes a few seconds. We’ll notify you once the analysis is complete.'**
  String get aiAnalysisWaitBody;

  /// No description provided for @aiAnalysisSamplePart.
  ///
  /// In en, this message translates to:
  /// **'Headlight'**
  String get aiAnalysisSamplePart;

  /// No description provided for @aiResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Review Part'**
  String get aiResultsTitle;

  /// No description provided for @aiResultsBody.
  ///
  /// In en, this message translates to:
  /// **'Check what our AI found, and the vehicles this part fits.'**
  String get aiResultsBody;

  /// No description provided for @aiResultsIdentified.
  ///
  /// In en, this message translates to:
  /// **'Part Identified'**
  String get aiResultsIdentified;

  /// No description provided for @aiResultsConfidence.
  ///
  /// In en, this message translates to:
  /// **'Confidence:'**
  String get aiResultsConfidence;

  /// No description provided for @aiResultsPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo {number}'**
  String aiResultsPhoto(int number);

  /// No description provided for @aiResultsDetails.
  ///
  /// In en, this message translates to:
  /// **'Detected Details'**
  String get aiResultsDetails;

  /// No description provided for @aiResultsOem.
  ///
  /// In en, this message translates to:
  /// **'OEM number'**
  String get aiResultsOem;

  /// No description provided for @aiResultsEditTitle.
  ///
  /// In en, this message translates to:
  /// **'You Can Edit'**
  String get aiResultsEditTitle;

  /// No description provided for @aiResultsEditBody.
  ///
  /// In en, this message translates to:
  /// **'Please review the detected details and make changes if needed before listing the part.'**
  String get aiResultsEditBody;

  /// No description provided for @aiResultsUse.
  ///
  /// In en, this message translates to:
  /// **'Use These Details'**
  String get aiResultsUse;

  /// No description provided for @aiResultsPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get aiResultsPrice;

  /// No description provided for @aiResultsStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage location'**
  String get aiResultsStorage;

  /// No description provided for @aiSampleCategory.
  ///
  /// In en, this message translates to:
  /// **'Headlights'**
  String get aiSampleCategory;

  /// No description provided for @aiSampleDescription.
  ///
  /// In en, this message translates to:
  /// **'Left headlight assembly for Toyota, in good used condition. OEM number 81170-02E60.'**
  String get aiSampleDescription;

  /// No description provided for @aiEditGenerated.
  ///
  /// In en, this message translates to:
  /// **'AI Generated (Editable)'**
  String get aiEditGenerated;

  /// No description provided for @aiEditReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to AI Details'**
  String get aiEditReset;

  /// No description provided for @aiEditDiscard.
  ///
  /// In en, this message translates to:
  /// **'Your changes to these details will be lost.'**
  String get aiEditDiscard;

  /// No description provided for @aiSampleTitle.
  ///
  /// In en, this message translates to:
  /// **'Headlight (Left Side)'**
  String get aiSampleTitle;

  /// No description provided for @aiSamplePartName.
  ///
  /// In en, this message translates to:
  /// **'Headlight (Left)'**
  String get aiSamplePartName;

  /// No description provided for @compatibilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Compatibility'**
  String get compatibilityTitle;

  /// No description provided for @compatibilityBody.
  ///
  /// In en, this message translates to:
  /// **'AI-suggested compatible vehicles for this part based on OEM data and vehicle fitment.'**
  String get compatibilityBody;

  /// No description provided for @compatibilityOem.
  ///
  /// In en, this message translates to:
  /// **'OEM:'**
  String get compatibilityOem;

  /// No description provided for @compatibilityVehicles.
  ///
  /// In en, this message translates to:
  /// **'Compatible Vehicles ({count})'**
  String compatibilityVehicles(int count);

  /// No description provided for @compatibilityHighMatch.
  ///
  /// In en, this message translates to:
  /// **'High Match (AI)'**
  String get compatibilityHighMatch;

  /// No description provided for @compatibilityCompatible.
  ///
  /// In en, this message translates to:
  /// **'Compatible'**
  String get compatibilityCompatible;

  /// No description provided for @compatibilityNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get compatibilityNoteTitle;

  /// No description provided for @compatibilityNote.
  ///
  /// In en, this message translates to:
  /// **'Compatibility is based on OEM and vehicle fitment data. Please confirm with the customer’s vehicle details before selling.'**
  String get compatibilityNote;

  /// No description provided for @compatibilityEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Compatibility'**
  String get compatibilityEdit;

  /// No description provided for @compatibilityContinue.
  ///
  /// In en, this message translates to:
  /// **'Confirm Vehicles'**
  String get compatibilityContinue;

  /// No description provided for @compatibilityEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Compatibility'**
  String get compatibilityEditTitle;

  /// No description provided for @compatibilityEditBody.
  ///
  /// In en, this message translates to:
  /// **'Tap a vehicle to select it, remove the ones that don’t fit, or add others.'**
  String get compatibilityEditBody;

  /// No description provided for @compatibilityAdded.
  ///
  /// In en, this message translates to:
  /// **'Added by you'**
  String get compatibilityAdded;

  /// No description provided for @compatibilityEmpty.
  ///
  /// In en, this message translates to:
  /// **'No vehicles yet. Add the ones this part fits.'**
  String get compatibilityEmpty;

  /// No description provided for @compatibilitySampleTitle.
  ///
  /// In en, this message translates to:
  /// **'Headlight Assembly (Left Side)'**
  String get compatibilitySampleTitle;

  /// No description provided for @addPartVehiclesUnmatched.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t add these automatically: {vehicles}. Please add the vehicles yourself.'**
  String addPartVehiclesUnmatched(String vehicles);

  /// No description provided for @packagingTitle.
  ///
  /// In en, this message translates to:
  /// **'Packaging Information'**
  String get packagingTitle;

  /// No description provided for @packagingBody.
  ///
  /// In en, this message translates to:
  /// **'Add the package size, weight and handling details for safe shipping and delivery.'**
  String get packagingBody;

  /// No description provided for @packagingDimensions.
  ///
  /// In en, this message translates to:
  /// **'Package Dimensions'**
  String get packagingDimensions;

  /// No description provided for @packagingDimensionsBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the outer package size (after packing).'**
  String get packagingDimensionsBody;

  /// No description provided for @packagingDimensionsInfo.
  ///
  /// In en, this message translates to:
  /// **'Measure the outside of the closed box, at its longest, widest and highest points.'**
  String get packagingDimensionsInfo;

  /// No description provided for @packagingCm.
  ///
  /// In en, this message translates to:
  /// **'cm'**
  String get packagingCm;

  /// No description provided for @packagingInch.
  ///
  /// In en, this message translates to:
  /// **'inch'**
  String get packagingInch;

  /// No description provided for @packagingKg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get packagingKg;

  /// No description provided for @packagingLength.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get packagingLength;

  /// No description provided for @packagingWidth.
  ///
  /// In en, this message translates to:
  /// **'Width'**
  String get packagingWidth;

  /// No description provided for @packagingHeight.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get packagingHeight;

  /// No description provided for @packagingWeightTitle.
  ///
  /// In en, this message translates to:
  /// **'Package Weight'**
  String get packagingWeightTitle;

  /// No description provided for @packagingWeightBody.
  ///
  /// In en, this message translates to:
  /// **'Total weight including the part and packaging.'**
  String get packagingWeightBody;

  /// No description provided for @packagingWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get packagingWeight;

  /// No description provided for @packagingInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number above 0'**
  String get packagingInvalid;

  /// No description provided for @packagingTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Too large'**
  String get packagingTooLarge;

  /// No description provided for @packagingRequired.
  ///
  /// In en, this message translates to:
  /// **'Required to sell this part'**
  String get packagingRequired;

  /// No description provided for @packagingHandling.
  ///
  /// In en, this message translates to:
  /// **'Handling & Packing'**
  String get packagingHandling;

  /// No description provided for @packagingHandlingBody.
  ///
  /// In en, this message translates to:
  /// **'Select the packing and handling options.'**
  String get packagingHandlingBody;

  /// No description provided for @packagingStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard Packing'**
  String get packagingStandard;

  /// No description provided for @packagingStandardBody.
  ///
  /// In en, this message translates to:
  /// **'Box + Bubble Wrap'**
  String get packagingStandardBody;

  /// No description provided for @packagingFragile.
  ///
  /// In en, this message translates to:
  /// **'Fragile Item'**
  String get packagingFragile;

  /// No description provided for @packagingFragileBody.
  ///
  /// In en, this message translates to:
  /// **'Extra Protection'**
  String get packagingFragileBody;

  /// No description provided for @packagingWater.
  ///
  /// In en, this message translates to:
  /// **'Water Protection'**
  String get packagingWater;

  /// No description provided for @packagingWaterBody.
  ///
  /// In en, this message translates to:
  /// **'Moisture Resistant'**
  String get packagingWaterBody;

  /// No description provided for @packagingNotes.
  ///
  /// In en, this message translates to:
  /// **'Handling Notes'**
  String get packagingNotes;

  /// No description provided for @packagingOptional.
  ///
  /// In en, this message translates to:
  /// **'(Optional)'**
  String get packagingOptional;

  /// No description provided for @packagingNotesHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Packed with bubble wrap and a sturdy box. Handle with care.'**
  String get packagingNotesHint;

  /// No description provided for @packagingSaveLater.
  ///
  /// In en, this message translates to:
  /// **'Save & Continue Later'**
  String get packagingSaveLater;

  /// No description provided for @packagingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue to Price'**
  String get packagingContinue;

  /// No description provided for @packagingSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved as a draft in your listings'**
  String get packagingSaved;

  /// No description provided for @priceTitle.
  ///
  /// In en, this message translates to:
  /// **'Set Your Price'**
  String get priceTitle;

  /// No description provided for @priceBody.
  ///
  /// In en, this message translates to:
  /// **'Keep the suggested price or type your own.'**
  String get priceBody;

  /// No description provided for @priceCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition: {condition}'**
  String priceCondition(String condition);

  /// No description provided for @priceMarket.
  ///
  /// In en, this message translates to:
  /// **'Market Price Analysis'**
  String get priceMarket;

  /// No description provided for @priceLowest.
  ///
  /// In en, this message translates to:
  /// **'Lowest Price'**
  String get priceLowest;

  /// No description provided for @priceAverage.
  ///
  /// In en, this message translates to:
  /// **'Average Price'**
  String get priceAverage;

  /// No description provided for @priceHighest.
  ///
  /// In en, this message translates to:
  /// **'Highest Price'**
  String get priceHighest;

  /// No description provided for @priceSuggested.
  ///
  /// In en, this message translates to:
  /// **'AI Suggested Price'**
  String get priceSuggested;

  /// No description provided for @priceSuggestedInfo.
  ///
  /// In en, this message translates to:
  /// **'This is only a suggestion: you always decide the final price.'**
  String get priceSuggestedInfo;

  /// No description provided for @priceBest.
  ///
  /// In en, this message translates to:
  /// **'Best Price'**
  String get priceBest;

  /// No description provided for @priceEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimated based on {count} similar listings and current market demand.'**
  String priceEstimate(int count);

  /// No description provided for @priceEstimateCondition.
  ///
  /// In en, this message translates to:
  /// **'Estimated based on {count} similar listings, part condition ({condition}) and current market demand.'**
  String priceEstimateCondition(int count, String condition);

  /// No description provided for @priceRange.
  ///
  /// In en, this message translates to:
  /// **'Price Range Insight'**
  String get priceRange;

  /// No description provided for @priceLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get priceLow;

  /// No description provided for @priceHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get priceHigh;

  /// No description provided for @priceRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get priceRecommended;

  /// No description provided for @priceYours.
  ///
  /// In en, this message translates to:
  /// **'Your price'**
  String get priceYours;

  /// No description provided for @priceDragHint.
  ///
  /// In en, this message translates to:
  /// **'Drag the marker to change the price.'**
  String get priceDragHint;

  /// No description provided for @priceTipTitle.
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get priceTipTitle;

  /// No description provided for @priceTip.
  ///
  /// In en, this message translates to:
  /// **'Pricing at {price} gives you a higher chance of faster sales with a good return.'**
  String priceTip(String price);

  /// No description provided for @priceUseSuggested.
  ///
  /// In en, this message translates to:
  /// **'Use Suggested Price'**
  String get priceUseSuggested;

  /// No description provided for @priceOwn.
  ///
  /// In en, this message translates to:
  /// **'Your price (€)'**
  String get priceOwn;

  /// No description provided for @reviewVehicles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No vehicles yet} =1{Fits 1 vehicle} other{Fits {count} vehicles}}'**
  String reviewVehicles(int count);

  /// No description provided for @reviewVehiclesCheck.
  ///
  /// In en, this message translates to:
  /// **'Please check these vehicles'**
  String get reviewVehiclesCheck;

  /// No description provided for @priceContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue with {price}'**
  String priceContinue(String price);

  /// No description provided for @previewTitle.
  ///
  /// In en, this message translates to:
  /// **'Listing Preview'**
  String get previewTitle;

  /// No description provided for @previewBody.
  ///
  /// In en, this message translates to:
  /// **'Review your part listing before publishing it to the marketplace.'**
  String get previewBody;

  /// No description provided for @previewOpen.
  ///
  /// In en, this message translates to:
  /// **'Preview Listing'**
  String get previewOpen;

  /// No description provided for @previewEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Listing'**
  String get previewEdit;

  /// No description provided for @previewDetails.
  ///
  /// In en, this message translates to:
  /// **'Listing Details'**
  String get previewDetails;

  /// No description provided for @previewPartNumber.
  ///
  /// In en, this message translates to:
  /// **'Part Number'**
  String get previewPartNumber;

  /// No description provided for @previewQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get previewQuantity;

  /// No description provided for @previewVehicles.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Compatibility'**
  String get previewVehicles;

  /// No description provided for @previewShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all ({count})'**
  String previewShowAll(int count);

  /// No description provided for @previewPackaging.
  ///
  /// In en, this message translates to:
  /// **'Packaging & Shipping'**
  String get previewPackaging;

  /// No description provided for @previewNoPackaging.
  ///
  /// In en, this message translates to:
  /// **'Not added (optional)'**
  String get previewNoPackaging;

  /// No description provided for @previewExpand.
  ///
  /// In en, this message translates to:
  /// **'Enlarge photo'**
  String get previewExpand;

  /// No description provided for @previewPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo {number} of {count}'**
  String previewPhoto(int number, int count);

  /// No description provided for @publishAddMissing.
  ///
  /// In en, this message translates to:
  /// **'Add Missing Details'**
  String get publishAddMissing;

  /// No description provided for @publishVehicles.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get publishVehicles;

  /// No description provided for @publishPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get publishPhotos;

  /// No description provided for @publishMissing.
  ///
  /// In en, this message translates to:
  /// **'Still needed: {fields}.'**
  String publishMissing(String fields);

  /// No description provided for @publishUnmatched.
  ///
  /// In en, this message translates to:
  /// **'Not in our catalogue yet, so not included: {vehicles}.'**
  String publishUnmatched(String vehicles);

  /// No description provided for @addPartAiTab.
  ///
  /// In en, this message translates to:
  /// **'AI mode'**
  String get addPartAiTab;

  /// No description provided for @addPartManualTab.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get addPartManualTab;

  /// No description provided for @addPartDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'The photos and details you added will be lost.'**
  String get addPartDiscardBody;

  /// No description provided for @addPartManualTitle.
  ///
  /// In en, this message translates to:
  /// **'Manual Part Entry'**
  String get addPartManualTitle;

  /// No description provided for @addPartManualBody.
  ///
  /// In en, this message translates to:
  /// **'Create a new listing by entering the part details yourself, without AI.'**
  String get addPartManualBody;

  /// No description provided for @addPartSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save as Draft'**
  String get addPartSaveDraft;

  /// No description provided for @addPartDraftInvalid.
  ///
  /// In en, this message translates to:
  /// **'Add a part name and correct the highlighted fields to save the draft.'**
  String get addPartDraftInvalid;

  /// No description provided for @addPartTitle.
  ///
  /// In en, this message translates to:
  /// **'Add new part'**
  String get addPartTitle;

  /// No description provided for @addPartBody.
  ///
  /// In en, this message translates to:
  /// **'List a new auto part in your store and reach more buyers on Thriio.'**
  String get addPartBody;

  /// No description provided for @addPartInfoSection.
  ///
  /// In en, this message translates to:
  /// **'Part information'**
  String get addPartInfoSection;

  /// No description provided for @addPartNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Part name'**
  String get addPartNameLabel;

  /// No description provided for @addPartChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get addPartChoose;

  /// No description provided for @addPartPricingSection.
  ///
  /// In en, this message translates to:
  /// **'Pricing'**
  String get addPartPricingSection;

  /// No description provided for @addPartDetailsSection.
  ///
  /// In en, this message translates to:
  /// **'Product details'**
  String get addPartDetailsSection;

  /// No description provided for @addPartImagesSection.
  ///
  /// In en, this message translates to:
  /// **'Product images'**
  String get addPartImagesSection;

  /// No description provided for @addPartImagesHint.
  ///
  /// In en, this message translates to:
  /// **'Upload clear photos of the part (max {max}). The first one is the cover.'**
  String addPartImagesHint(int max);

  /// No description provided for @addPartSubmit.
  ///
  /// In en, this message translates to:
  /// **'Publish Listing'**
  String get addPartSubmit;

  /// No description provided for @addPartSavedAsDraft.
  ///
  /// In en, this message translates to:
  /// **'Saved as a draft. {reason}'**
  String addPartSavedAsDraft(String reason);

  /// No description provided for @listingStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get listingStatusDraft;

  /// No description provided for @listingStatusPublished.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get listingStatusPublished;

  /// No description provided for @listingStatusReserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get listingStatusReserved;

  /// No description provided for @listingStatusSold.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get listingStatusSold;

  /// No description provided for @listingStatusArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get listingStatusArchived;

  /// No description provided for @listingConditionNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get listingConditionNew;

  /// No description provided for @listingConditionUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get listingConditionUsed;

  /// No description provided for @listingConditionRefurbished.
  ///
  /// In en, this message translates to:
  /// **'Refurbished'**
  String get listingConditionRefurbished;

  /// No description provided for @listingViewTitle.
  ///
  /// In en, this message translates to:
  /// **'Listing'**
  String get listingViewTitle;

  /// No description provided for @listingTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get listingTitleLabel;

  /// No description provided for @listingTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Alternator Valeo – Peugeot 208'**
  String get listingTitleHint;

  /// No description provided for @listingTooShort.
  ///
  /// In en, this message translates to:
  /// **'At least {min} characters'**
  String listingTooShort(int min);

  /// No description provided for @listingPhotoCover.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get listingPhotoCover;

  /// No description provided for @listingPhotoAdd.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get listingPhotoAdd;

  /// No description provided for @listingPhotoEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit photos'**
  String get listingPhotoEdit;

  /// No description provided for @listingPhotoCamera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get listingPhotoCamera;

  /// No description provided for @listingPhotoGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from the gallery'**
  String get listingPhotoGallery;

  /// No description provided for @listingPhotoFile.
  ///
  /// In en, this message translates to:
  /// **'Upload a file'**
  String get listingPhotoFile;

  /// No description provided for @listingQuantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Stock quantity'**
  String get listingQuantityLabel;

  /// No description provided for @listingQuantityInvalid.
  ///
  /// In en, this message translates to:
  /// **'From 1 to {max}'**
  String listingQuantityInvalid(int max);

  /// No description provided for @listingStockCount.
  ///
  /// In en, this message translates to:
  /// **'{count} in stock'**
  String listingStockCount(int count);

  /// No description provided for @listingPhotoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get listingPhotoRemove;

  /// No description provided for @listingCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get listingCategoryLabel;

  /// No description provided for @listingCategoryPick.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get listingCategoryPick;

  /// No description provided for @listingCategoryChosen.
  ///
  /// In en, this message translates to:
  /// **'Category chosen'**
  String get listingCategoryChosen;

  /// No description provided for @listingCategorySearch.
  ///
  /// In en, this message translates to:
  /// **'Search categories'**
  String get listingCategorySearch;

  /// No description provided for @listingConditionLabel.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get listingConditionLabel;

  /// No description provided for @listingBrandLabel.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get listingBrandLabel;

  /// No description provided for @listingBrandHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Valeo, Bosch'**
  String get listingBrandHint;

  /// No description provided for @listingOemLabel.
  ///
  /// In en, this message translates to:
  /// **'OEM / part number'**
  String get listingOemLabel;

  /// No description provided for @listingOemHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 27060-0D120'**
  String get listingOemHint;

  /// No description provided for @listingDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get listingDescriptionLabel;

  /// No description provided for @listingDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Condition, mileage, what\'s included, any marks…'**
  String get listingDescriptionHint;

  /// No description provided for @listingStorageHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 1st floor - left shelf B2'**
  String get listingStorageHint;

  /// No description provided for @listingStorageTooLong.
  ///
  /// In en, this message translates to:
  /// **'At most {max} characters.'**
  String listingStorageTooLong(int max);

  /// No description provided for @listingFitmentSection.
  ///
  /// In en, this message translates to:
  /// **'Vehicle compatibility'**
  String get listingFitmentSection;

  /// No description provided for @listingFitmentHint.
  ///
  /// In en, this message translates to:
  /// **'Add every model it fits: buyers search by vehicle.'**
  String get listingFitmentHint;

  /// No description provided for @listingFitmentAdd.
  ///
  /// In en, this message translates to:
  /// **'Add vehicles'**
  String get listingFitmentAdd;

  /// No description provided for @listingFitmentRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {vehicle}'**
  String listingFitmentRemove(String vehicle);

  /// No description provided for @listingPriceSection.
  ///
  /// In en, this message translates to:
  /// **'Price and delivery'**
  String get listingPriceSection;

  /// No description provided for @listingPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price (€)'**
  String get listingPriceLabel;

  /// No description provided for @listingPriceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a price, e.g. 49.90'**
  String get listingPriceInvalid;

  /// No description provided for @listingPriceTooHigh.
  ///
  /// In en, this message translates to:
  /// **'At most €100,000'**
  String get listingPriceTooHigh;

  /// No description provided for @listingDeliveryLabel.
  ///
  /// In en, this message translates to:
  /// **'Delivery time (working days)'**
  String get listingDeliveryLabel;

  /// No description provided for @listingDeliveryFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get listingDeliveryFrom;

  /// No description provided for @listingDeliveryTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get listingDeliveryTo;

  /// No description provided for @listingDeliveryInvalid.
  ///
  /// In en, this message translates to:
  /// **'From 1 to {max} days, the first no more than the second'**
  String listingDeliveryInvalid(int max);

  /// No description provided for @listingRequiredPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add at least one photo'**
  String get listingRequiredPhoto;

  /// No description provided for @listingRequiredCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get listingRequiredCategory;

  /// No description provided for @listingRequiredCondition.
  ///
  /// In en, this message translates to:
  /// **'Choose the condition'**
  String get listingRequiredCondition;

  /// No description provided for @listingRequiredBrand.
  ///
  /// In en, this message translates to:
  /// **'Enter the brand'**
  String get listingRequiredBrand;

  /// No description provided for @listingRequiredOem.
  ///
  /// In en, this message translates to:
  /// **'Enter the OEM / part number'**
  String get listingRequiredOem;

  /// No description provided for @listingRequiredFitment.
  ///
  /// In en, this message translates to:
  /// **'Add at least one vehicle'**
  String get listingRequiredFitment;

  /// No description provided for @listingSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get listingSaveDraft;

  /// No description provided for @listingPublish.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get listingPublish;

  /// No description provided for @listingSaved.
  ///
  /// In en, this message translates to:
  /// **'Draft saved'**
  String get listingSaved;

  /// No description provided for @listingPublished.
  ///
  /// In en, this message translates to:
  /// **'Your part is on sale'**
  String get listingPublished;

  /// No description provided for @publishedTitle.
  ///
  /// In en, this message translates to:
  /// **'Listing Published!'**
  String get publishedTitle;

  /// No description provided for @publishedBody.
  ///
  /// In en, this message translates to:
  /// **'Your part has been successfully listed on Thriio Marketplace.'**
  String get publishedBody;

  /// No description provided for @publishedLiveBadge.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get publishedLiveBadge;

  /// No description provided for @publishedLive.
  ///
  /// In en, this message translates to:
  /// **'Your listing is now live and visible to buyers.'**
  String get publishedLive;

  /// No description provided for @publishedView.
  ///
  /// In en, this message translates to:
  /// **'View Listing'**
  String get publishedView;

  /// No description provided for @publishedAddAnother.
  ///
  /// In en, this message translates to:
  /// **'Add Another Part'**
  String get publishedAddAnother;

  /// No description provided for @publishedMyListings.
  ///
  /// In en, this message translates to:
  /// **'Go to My Listings'**
  String get publishedMyListings;

  /// No description provided for @updatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Listing Updated!'**
  String get updatedTitle;

  /// No description provided for @updatedBody.
  ///
  /// In en, this message translates to:
  /// **'Your changes have been saved on Thriio Marketplace.'**
  String get updatedBody;

  /// No description provided for @updatedViewHint.
  ///
  /// In en, this message translates to:
  /// **'Check your changes, or edit them there'**
  String get updatedViewHint;

  /// No description provided for @previewSavedBody.
  ///
  /// In en, this message translates to:
  /// **'Your part listing, with all its details.'**
  String get previewSavedBody;

  /// No description provided for @editPartTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Part Information'**
  String get editPartTitle;

  /// No description provided for @editPartBodyAi.
  ///
  /// In en, this message translates to:
  /// **'Review and correct the AI-generated details of your part.'**
  String get editPartBodyAi;

  /// No description provided for @editPartBody.
  ///
  /// In en, this message translates to:
  /// **'Review and correct the details of your part.'**
  String get editPartBody;

  /// No description provided for @editPartDetails.
  ///
  /// In en, this message translates to:
  /// **'Part Details'**
  String get editPartDetails;

  /// No description provided for @editPartBrand.
  ///
  /// In en, this message translates to:
  /// **'Manufacturer / Brand'**
  String get editPartBrand;

  /// No description provided for @editPartCategory.
  ///
  /// In en, this message translates to:
  /// **'Part category'**
  String get editPartCategory;

  /// No description provided for @editPartUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo Changes'**
  String get editPartUndo;

  /// No description provided for @editPartSave.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get editPartSave;

  /// No description provided for @editPartSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes saved. Your part is on sale.'**
  String get editPartSaved;

  /// No description provided for @editPartOffSale.
  ///
  /// In en, this message translates to:
  /// **'Your part is off sale for now and kept as a draft. {reason}'**
  String editPartOffSale(String reason);

  /// No description provided for @listingUnpublish.
  ///
  /// In en, this message translates to:
  /// **'Take off sale'**
  String get listingUnpublish;

  /// No description provided for @listingUnpublished.
  ///
  /// In en, this message translates to:
  /// **'Off sale: kept as a draft'**
  String get listingUnpublished;

  /// No description provided for @listingArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get listingArchive;

  /// No description provided for @listingArchiveConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive this listing?'**
  String get listingArchiveConfirmTitle;

  /// No description provided for @listingArchiveConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'It goes off sale for good. This can\'t be undone.'**
  String get listingArchiveConfirmBody;

  /// No description provided for @listingArchived.
  ///
  /// In en, this message translates to:
  /// **'Listing archived'**
  String get listingArchived;

  /// No description provided for @listingBannerReserved.
  ///
  /// In en, this message translates to:
  /// **'A buyer is paying for this part, so it can\'t be changed now.'**
  String get listingBannerReserved;

  /// No description provided for @listingBannerSold.
  ///
  /// In en, this message translates to:
  /// **'Sold. It stays here for your records.'**
  String get listingBannerSold;

  /// No description provided for @listingBannerArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived: off sale for good.'**
  String get listingBannerArchived;

  /// No description provided for @listingDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get listingDiscardTitle;

  /// No description provided for @listingDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'Your changes to this draft will be lost.'**
  String get listingDiscardBody;

  /// No description provided for @listingDiscard.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get listingDiscard;

  /// No description provided for @listingKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get listingKeepEditing;

  /// No description provided for @listingNotVerifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification first'**
  String get listingNotVerifiedTitle;

  /// No description provided for @listingErrorNotEditable.
  ///
  /// In en, this message translates to:
  /// **'Only a draft can be changed.'**
  String get listingErrorNotEditable;

  /// No description provided for @listingErrorIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Complete the highlighted fields to publish.'**
  String get listingErrorIncomplete;

  /// No description provided for @listingErrorNotVerified.
  ///
  /// In en, this message translates to:
  /// **'You can publish once your seller account is verified. Your draft is saved.'**
  String get listingErrorNotVerified;

  /// No description provided for @listingErrorTooManyPhotos.
  ///
  /// In en, this message translates to:
  /// **'At most {max} photos.'**
  String listingErrorTooManyPhotos(int max);

  /// No description provided for @listingErrorInvalidImage.
  ///
  /// In en, this message translates to:
  /// **'Use a JPG, PNG, WebP or HEIC photo under 8 MB.'**
  String get listingErrorInvalidImage;

  /// No description provided for @listingErrorWrongStatus.
  ///
  /// In en, this message translates to:
  /// **'This listing changed in the meantime. Pull down to refresh.'**
  String get listingErrorWrongStatus;

  /// No description provided for @listingErrorCatalogue.
  ///
  /// In en, this message translates to:
  /// **'A category or vehicle is no longer available. Choose another one.'**
  String get listingErrorCatalogue;

  /// No description provided for @listingCatalogueFailed.
  ///
  /// In en, this message translates to:
  /// **'The list couldn\'t be loaded.'**
  String get listingCatalogueFailed;

  /// No description provided for @listingVehiclesTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicles it fits'**
  String get listingVehiclesTitle;

  /// No description provided for @listingVehiclesSearchMakes.
  ///
  /// In en, this message translates to:
  /// **'Search makes'**
  String get listingVehiclesSearchMakes;

  /// No description provided for @listingVehiclesDone.
  ///
  /// In en, this message translates to:
  /// **'Done ({count})'**
  String listingVehiclesDone(int count);

  /// No description provided for @listingVehiclesSelected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 model chosen} other{{count} models chosen}}'**
  String listingVehiclesSelected(int count);

  /// No description provided for @listingVehiclesSearchModels.
  ///
  /// In en, this message translates to:
  /// **'Search a model, generation or year'**
  String get listingVehiclesSearchModels;

  /// No description provided for @listingVehiclesNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No model matches your search.'**
  String get listingVehiclesNoMatch;

  /// No description provided for @listingVehiclesNone.
  ///
  /// In en, this message translates to:
  /// **'No models for this make yet.'**
  String get listingVehiclesNone;

  /// No description provided for @sellerListingsTitle.
  ///
  /// In en, this message translates to:
  /// **'My Inventory'**
  String get sellerListingsTitle;

  /// No description provided for @inventorySearch.
  ///
  /// In en, this message translates to:
  /// **'Search by part name, OEM or brand…'**
  String get inventorySearch;

  /// No description provided for @inventoryClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get inventoryClearSearch;

  /// No description provided for @inventoryFilter.
  ///
  /// In en, this message translates to:
  /// **'Sort and filter'**
  String get inventoryFilter;

  /// No description provided for @inventoryCount.
  ///
  /// In en, this message translates to:
  /// **'{label} ({count})'**
  String inventoryCount(String label, int count);

  /// No description provided for @inventoryOem.
  ///
  /// In en, this message translates to:
  /// **'OEM: {number}'**
  String inventoryOem(String number);

  /// No description provided for @inventoryStock.
  ///
  /// In en, this message translates to:
  /// **'Stock: {count}'**
  String inventoryStock(int count);

  /// No description provided for @inventorySoldOn.
  ///
  /// In en, this message translates to:
  /// **'Sold on: {date}'**
  String inventorySoldOn(String date);

  /// No description provided for @inventoryRemoveFilter.
  ///
  /// In en, this message translates to:
  /// **'Remove this filter'**
  String get inventoryRemoveFilter;

  /// No description provided for @inventoryActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get inventoryActions;

  /// No description provided for @inventoryAdd.
  ///
  /// In en, this message translates to:
  /// **'Add New Listing'**
  String get inventoryAdd;

  /// No description provided for @inventoryNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No parts found'**
  String get inventoryNoMatch;

  /// No description provided for @inventoryShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all parts'**
  String get inventoryShowAll;

  /// No description provided for @inventorySort.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get inventorySort;

  /// No description provided for @inventorySortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get inventorySortNewest;

  /// No description provided for @inventorySortPriceLow.
  ///
  /// In en, this message translates to:
  /// **'Lowest price'**
  String get inventorySortPriceLow;

  /// No description provided for @inventorySortPriceHigh.
  ///
  /// In en, this message translates to:
  /// **'Highest price'**
  String get inventorySortPriceHigh;

  /// No description provided for @inventorySortStock.
  ///
  /// In en, this message translates to:
  /// **'Lowest stock'**
  String get inventorySortStock;

  /// No description provided for @inventoryAnyCondition.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get inventoryAnyCondition;

  /// No description provided for @inventoryApply.
  ///
  /// In en, this message translates to:
  /// **'Show parts'**
  String get inventoryApply;

  /// No description provided for @sellerOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'Orders received'**
  String get sellerOrdersTitle;

  /// No description provided for @sellerNewListingTitle.
  ///
  /// In en, this message translates to:
  /// **'New listing'**
  String get sellerNewListingTitle;

  /// No description provided for @sellerPayoutsTitle.
  ///
  /// In en, this message translates to:
  /// **'Payouts'**
  String get sellerPayoutsTitle;

  /// No description provided for @sellerDashTitleLead.
  ///
  /// In en, this message translates to:
  /// **'Seller'**
  String get sellerDashTitleLead;

  /// No description provided for @sellerDashTitleAccent.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get sellerDashTitleAccent;

  /// No description provided for @sellerDashSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage sales, listings and orders.'**
  String get sellerDashSubtitle;

  /// No description provided for @sellerDashVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified seller'**
  String get sellerDashVerified;

  /// No description provided for @sellerDashVerificationPending.
  ///
  /// In en, this message translates to:
  /// **'Verification in progress'**
  String get sellerDashVerificationPending;

  /// No description provided for @sellerDashVerificationRejected.
  ///
  /// In en, this message translates to:
  /// **'Verification refused'**
  String get sellerDashVerificationRejected;

  /// No description provided for @sellerDashVerificationDraft.
  ///
  /// In en, this message translates to:
  /// **'Verification to finish'**
  String get sellerDashVerificationDraft;

  /// No description provided for @sellerDashNotVerifiedBody.
  ///
  /// In en, this message translates to:
  /// **'Your parts go on sale once Thriio has verified your business.'**
  String get sellerDashNotVerifiedBody;

  /// No description provided for @sellerDashSeeVerification.
  ///
  /// In en, this message translates to:
  /// **'See verification'**
  String get sellerDashSeeVerification;

  /// No description provided for @sellerDashTodaySales.
  ///
  /// In en, this message translates to:
  /// **'Today\'s sales'**
  String get sellerDashTodaySales;

  /// No description provided for @sellerDashTotalOrders.
  ///
  /// In en, this message translates to:
  /// **'Total orders'**
  String get sellerDashTotalOrders;

  /// No description provided for @sellerDashOnSale.
  ///
  /// In en, this message translates to:
  /// **'Listings on sale'**
  String get sellerDashOnSale;

  /// No description provided for @sellerDashToShip.
  ///
  /// In en, this message translates to:
  /// **'To ship'**
  String get sellerDashToShip;

  /// No description provided for @sellerDashSalesSummary.
  ///
  /// In en, this message translates to:
  /// **'Sales summary'**
  String get sellerDashSalesSummary;

  /// No description provided for @sellerDashTotalRevenue.
  ///
  /// In en, this message translates to:
  /// **'Total revenue'**
  String get sellerDashTotalRevenue;

  /// No description provided for @sellerDashLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get sellerDashLast7Days;

  /// No description provided for @sellerDashLast4Weeks.
  ///
  /// In en, this message translates to:
  /// **'Last 4 weeks'**
  String get sellerDashLast4Weeks;

  /// No description provided for @sellerDashVsYesterday.
  ///
  /// In en, this message translates to:
  /// **'vs. yesterday'**
  String get sellerDashVsYesterday;

  /// No description provided for @sellerDashVsPrevious7Days.
  ///
  /// In en, this message translates to:
  /// **'vs. previous 7 days'**
  String get sellerDashVsPrevious7Days;

  /// No description provided for @sellerDashVsPrevious4Weeks.
  ///
  /// In en, this message translates to:
  /// **'vs. previous 4 weeks'**
  String get sellerDashVsPrevious4Weeks;

  /// No description provided for @sellerDashChartLabel.
  ///
  /// In en, this message translates to:
  /// **'Sales chart, {period}: {total}'**
  String sellerDashChartLabel(String period, String total);

  /// No description provided for @sellerDashListingsOverview.
  ///
  /// In en, this message translates to:
  /// **'Listings overview'**
  String get sellerDashListingsOverview;

  /// No description provided for @sellerDashViewListings.
  ///
  /// In en, this message translates to:
  /// **'View listings'**
  String get sellerDashViewListings;

  /// No description provided for @sellerDashListingsOnSale.
  ///
  /// In en, this message translates to:
  /// **'On sale'**
  String get sellerDashListingsOnSale;

  /// No description provided for @sellerDashListingsReserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get sellerDashListingsReserved;

  /// No description provided for @sellerDashListingsSold.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get sellerDashListingsSold;

  /// No description provided for @sellerDashListingsDrafts.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get sellerDashListingsDrafts;

  /// No description provided for @sellerDashRecentOrders.
  ///
  /// In en, this message translates to:
  /// **'Recent orders'**
  String get sellerDashRecentOrders;

  /// No description provided for @sellerDashViewAllOrders.
  ///
  /// In en, this message translates to:
  /// **'View all orders'**
  String get sellerDashViewAllOrders;

  /// No description provided for @sellerDashNoOrders.
  ///
  /// In en, this message translates to:
  /// **'No orders yet. They will appear here.'**
  String get sellerDashNoOrders;

  /// No description provided for @sellerDashAwaitingPayment.
  ///
  /// In en, this message translates to:
  /// **'Awaiting payment'**
  String get sellerDashAwaitingPayment;

  /// No description provided for @sellerDashMoreParts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{+1 more part} other{+{count} more parts}}'**
  String sellerDashMoreParts(int count);

  /// No description provided for @sellerDashQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get sellerDashQuickActions;

  /// No description provided for @sellerDashAddPart.
  ///
  /// In en, this message translates to:
  /// **'Add a part'**
  String get sellerDashAddPart;

  /// No description provided for @sellerDashManageListings.
  ///
  /// In en, this message translates to:
  /// **'Manage listings'**
  String get sellerDashManageListings;

  /// No description provided for @sellerDashTopCategory.
  ///
  /// In en, this message translates to:
  /// **'Top category this week'**
  String get sellerDashTopCategory;

  /// No description provided for @sellerDashSoldThisWeek.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 part sold in 7 days} other{{count} parts sold in 7 days}}'**
  String sellerDashSoldThisWeek(int count);

  /// No description provided for @sellerDashNoTopCategory.
  ///
  /// In en, this message translates to:
  /// **'No sales this week yet.'**
  String get sellerDashNoTopCategory;

  /// No description provided for @sellerDashThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week\'s performance'**
  String get sellerDashThisWeek;

  /// No description provided for @sellerDashVsLastWeek.
  ///
  /// In en, this message translates to:
  /// **'vs. the 7 days before'**
  String get sellerDashVsLastWeek;

  /// No description provided for @sellerDashNoComparison.
  ///
  /// In en, this message translates to:
  /// **'Not enough sales yet to compare.'**
  String get sellerDashNoComparison;

  /// No description provided for @sellerDashSampleData.
  ///
  /// In en, this message translates to:
  /// **'Sample figures: you are not connected to the Thriio API.'**
  String get sellerDashSampleData;

  /// No description provided for @sellerDashLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Your dashboard couldn\'t be loaded.'**
  String get sellerDashLoadFailed;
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
