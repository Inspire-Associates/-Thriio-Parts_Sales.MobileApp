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
  /// **'Check your email'**
  String get codeTitle;

  /// No description provided for @codeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code we sent to {email}'**
  String codeSubtitle(String email);

  /// No description provided for @codeFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get codeFieldLabel;

  /// No description provided for @codeVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify and Log In'**
  String get codeVerify;

  /// No description provided for @codeResend.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get codeResend;

  /// No description provided for @codeResendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds}s'**
  String codeResendIn(int seconds);

  /// No description provided for @codeResent.
  ///
  /// In en, this message translates to:
  /// **'A new code is on its way.'**
  String get codeResent;

  /// No description provided for @codeChangeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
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
