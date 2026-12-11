// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Thriio';

  @override
  String get welcome => 'Welcome to Thriio';

  @override
  String get login => 'Log In';

  @override
  String get createAccount => 'Create Account';

  @override
  String get browseAsGuest => 'Browse as Guest';

  @override
  String get workshopBuyer => 'Workshop Buyer';

  @override
  String get sellerCompany => 'Seller Company';

  @override
  String get navHome => 'Home';

  @override
  String get navSearch => 'Search';

  @override
  String get navRequests => 'Requests';

  @override
  String get navOrders => 'Orders';

  @override
  String get navAccount => 'Account';

  @override
  String get profile => 'Profile';

  @override
  String get menu => 'Menu';

  @override
  String get notifications => 'Notifications';

  @override
  String get cart => 'Cart';

  @override
  String cartWithCount(int count) {
    return 'Cart, $count items';
  }

  @override
  String get homeBannerTaglineLine1 => 'Right Parts.';

  @override
  String get homeBannerTaglineLine2 => 'Smarter';

  @override
  String get homeBannerTaglineLine3 => 'Connections.';

  @override
  String get homeBannerVerifiedSellers => 'Verified Sellers';

  @override
  String get homeBannerFastDelivery => 'Fast Delivery';

  @override
  String get homeBannerQualityParts => 'Quality Parts';

  @override
  String get homeBannerFitTitle => 'Parts that fit your car';

  @override
  String get homeBannerFitSubtitle =>
      'Select your vehicle and see only compatible parts.';

  @override
  String get homeBannerSellTitle => 'Sell parts with AI';

  @override
  String get homeBannerSellSubtitle =>
      'Take a photo. We identify the part and suggest a price.';

  @override
  String homeBannerSlideLabel(int current, int total) {
    return 'Slide $current of $total';
  }

  @override
  String get homeSearchHint => 'Search parts or OEM number';

  @override
  String get homeSearchByPhoto => 'Search by photo';

  @override
  String get homeSelectVehicleTitle => 'Select Your Vehicle';

  @override
  String get homeSelectVehicleSubtitle => 'Choose make, model, year and engine';

  @override
  String get homeShopByCategory => 'Shop by Category';

  @override
  String get homeViewAll => 'View All';

  @override
  String get categoryEngineParts => 'Engine Parts';

  @override
  String get categoryElectrical => 'Electrical';

  @override
  String get categorySuspension => 'Suspension';

  @override
  String get categoryBodyParts => 'Body Parts';

  @override
  String get categoryLighting => 'Lighting';

  @override
  String get categoryFilters => 'Filters';

  @override
  String get categoryBeltsDrive => 'Belts & Drive';

  @override
  String get categoryMore => 'More Categories';

  @override
  String get homeFeaturedParts => 'Featured Parts';

  @override
  String get partVerifiedSeller => 'Verified Seller';

  @override
  String get partConditionNew => 'New';

  @override
  String get partConditionUsed => 'Used';

  @override
  String get partAddToCart => 'Add to cart';

  @override
  String partAddedToCart(String name) {
    return '$name added to cart';
  }

  @override
  String get partAddToFavourites => 'Add to favourites';

  @override
  String get partRemoveFromFavourites => 'Remove from favourites';

  @override
  String get homeRequestPartTitle => 'Request a Part';

  @override
  String get homeRequestPartSubtitle =>
      'Can\'t find what you need? Send a request to multiple sellers.';

  @override
  String get homeCreateRequest => 'Create Request';

  @override
  String get drawerLoginTitle => 'Log in or create an account';

  @override
  String get drawerLoginSubtitle =>
      'Buy and sell car parts, track orders, save vehicles.';

  @override
  String get drawerLanguage => 'Language';

  @override
  String get drawerForBusinesses => 'For businesses';

  @override
  String get drawerRegisterWorkshop => 'Register your workshop';

  @override
  String get drawerRegisterWorkshopSubtitle => 'Buy parts for your workshop';

  @override
  String get drawerBecomeSeller => 'Sell automotive parts';

  @override
  String get drawerBecomeSellerSubtitle => 'Open a verified seller account';

  @override
  String get accountTypeTitle => 'Create an account';

  @override
  String get accountTypeSubtitle =>
      'Choose the account that fits your business';

  @override
  String get back => 'Back';

  @override
  String get loginWelcomeBack => 'Welcome Back';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'Enter your email address';

  @override
  String get orContinueWith => 'Or continue with';

  @override
  String get emailRequired => 'Enter your email address';

  @override
  String get emailInvalid => 'Enter a valid email address';

  @override
  String get loginSubtitle => 'Log in with your email. No password needed.';

  @override
  String get loginContinue => 'Continue';

  @override
  String get loginEmailHelp => 'We\'ll email you a 6-digit code.';

  @override
  String get codeTitle => 'Check your email';

  @override
  String codeSubtitle(String email) {
    return 'Enter the 6-digit code we sent to $email';
  }

  @override
  String get codeFieldLabel => '6-digit code';

  @override
  String get codeVerify => 'Verify and Log In';

  @override
  String get codeResend => 'Resend code';

  @override
  String codeResendIn(int seconds) {
    return 'Resend code in ${seconds}s';
  }

  @override
  String get codeResent => 'A new code is on its way.';

  @override
  String get codeChangeEmail => 'Change email';

  @override
  String get codeRequired => 'Enter the 6-digit code';

  @override
  String get codeInvalid =>
      'That code isn\'t right. Please check the email and try again.';

  @override
  String get codeExpired =>
      'This code has expired. Tap Resend code to get a new one.';

  @override
  String get codeTooManyAttempts =>
      'Too many tries. Please wait a few minutes and try again.';

  @override
  String get authNetworkError =>
      'No connection. Check your internet and try again.';

  @override
  String get loginSuccess => 'You\'re logged in.';

  @override
  String socialComingSoon(String provider) {
    return '$provider sign-in is coming soon.';
  }
}
