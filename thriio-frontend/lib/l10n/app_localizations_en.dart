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
  String get codeTitle => 'Verify Your Email';

  @override
  String get codeFieldLabel => '6-digit code';

  @override
  String get codeVerify => 'Verify Email';

  @override
  String get codeResend => 'Resend Code';

  @override
  String get codeResent => 'A new code is on its way.';

  @override
  String get codeChangeEmail => 'Change Email Address';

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

  @override
  String get codeSentTo => 'We\'ve sent a 6-digit verification code to';

  @override
  String get codeDidntReceive => 'Didn\'t receive the code?';

  @override
  String get registerWorkshopTitle => 'Register Your Workshop';

  @override
  String get registerWorkshopSubtitle =>
      'Buy parts for your workshop and keep every invoice in one place.';

  @override
  String get registerQuickSignUp => 'Sign up faster with';

  @override
  String get registerOrFillDetails => 'Or enter your details';

  @override
  String get registerSectionWorkshop => 'Workshop details';

  @override
  String get registerSectionContact => 'Contact person';

  @override
  String get registerSectionBilling => 'Billing address';

  @override
  String get registerSectionDelivery => 'Delivery address';

  @override
  String get workshopNameLabel => 'Workshop name';

  @override
  String get workshopNameHint => 'e.g. Garage Dupont';

  @override
  String get siretLabel => 'SIRET number';

  @override
  String get siretHint => '14 digits';

  @override
  String get siretInvalid => 'Enter the 14-digit SIRET number';

  @override
  String get companyNumberLabel => 'Company registration number';

  @override
  String get companyNumberHint => 'As shown on your registration';

  @override
  String get vatLabel => 'VAT number (optional)';

  @override
  String get vatHint => 'e.g. FR12345678901';

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get fullNameHint => 'Enter your full name';

  @override
  String get emailAddressLabel => 'Email address';

  @override
  String get phoneLabel => 'Phone number (optional)';

  @override
  String get phoneHint => 'e.g. +33 6 12 34 56 78';

  @override
  String get phoneInvalid => 'Enter a valid phone number';

  @override
  String get countryLabel => 'Country / Region';

  @override
  String get addressLine1Label => 'Street address';

  @override
  String get addressLine1Hint => 'Number and street';

  @override
  String get addressLine2Label => 'Apartment, unit, etc. (optional)';

  @override
  String get addressLine2Hint => 'Building, floor, unit';

  @override
  String get postalCodeLabel => 'Postal code';

  @override
  String get postalCodeHint => 'e.g. 75001';

  @override
  String get postalCodeInvalid => 'Enter a valid postal code';

  @override
  String get cityLabel => 'City';

  @override
  String get cityHint => 'e.g. Paris';

  @override
  String get deliverySameAsBilling => 'Same as billing address';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get termsAgreement =>
      'I agree to the Terms of Service and Privacy Policy';

  @override
  String get termsRequired => 'Please accept the terms to continue';

  @override
  String get registerCreateAccount => 'Create Account';

  @override
  String get registerEmailHelp =>
      'We\'ll email you a code to verify this address.';

  @override
  String get registerFixErrors => 'Please check the highlighted fields.';

  @override
  String get emailAlreadyUsed =>
      'This email is already used by a Thriio account. Please use a different email.';

  @override
  String get registerSuccess => 'Workshop account created. Welcome to Thriio!';

  @override
  String socialFilled(String provider) {
    return 'Details added from $provider. Please complete the rest.';
  }

  @override
  String get registerHaveAccount => 'Already have an account?';

  @override
  String get countryFrance => 'France';

  @override
  String get countryBelgium => 'Belgium';

  @override
  String get countryLuxembourg => 'Luxembourg';

  @override
  String get countrySwitzerland => 'Switzerland';

  @override
  String get countryMonaco => 'Monaco';

  @override
  String registerStepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get registerNext => 'Next';

  @override
  String get registerPrevious => 'Back';

  @override
  String get registerStepAccount => 'Account';

  @override
  String get registerStepWorkshop => 'Workshop';

  @override
  String get registerStepAddress => 'Addresses';

  @override
  String get registerStepAccountTitle => 'Your account';

  @override
  String get registerStepWorkshopTitle => 'Workshop details';

  @override
  String get registerStepWorkshopSubtitle => 'Tell us about your business.';

  @override
  String get registerStepAddressTitle => 'Addresses';

  @override
  String get registerStepAddressSubtitle =>
      'Where should we send invoices and parts?';

  @override
  String get registerStepVerify => 'Verify';

  @override
  String get registerEmailVerified =>
      'Email verified. Now tell us about your workshop.';

  @override
  String get registerAccountExistsTitle => 'You already have an account';

  @override
  String get registerAccountExistsBody =>
      'This email is linked to an existing Thriio account. Log in to it, or use a different email to register your workshop.';

  @override
  String get registerUseAnotherEmail => 'Use another email';

  @override
  String get postalCodeNotFound =>
      'This postal code doesn\'t exist in the selected country';

  @override
  String get logout => 'Log out';

  @override
  String get logoutCancel => 'Cancel';

  @override
  String get logoutConfirmTitle => 'Log out?';

  @override
  String get logoutConfirmBody =>
      'You\'ll need to log in again to use your account.';

  @override
  String get logoutSuccess => 'You\'re logged out.';

  @override
  String get companyNumberAlreadyUsed =>
      'A workshop with this SIRET / company number is already registered. Check the number, or log in to the existing account.';

  @override
  String get accountWelcomeTitle => 'Welcome to Thriio';

  @override
  String get accountWelcomeSubtitle =>
      'Sign in to manage your orders, save your vehicles and get a personalised experience.';

  @override
  String get accountSignInRegister => 'Sign in / Register';

  @override
  String get accountNewToThriio => 'New to Thriio? Create an account';

  @override
  String get accountMyOrders => 'My orders';

  @override
  String get accountWorkshopOrders => 'Workshop orders';

  @override
  String get accountToPay => 'To pay';

  @override
  String get accountToShip => 'To ship';

  @override
  String get accountShipped => 'Shipped';

  @override
  String get accountToReview => 'To review';

  @override
  String get accountReturns => 'Returns';

  @override
  String get accountMyActivity => 'My activity';

  @override
  String get accountPurchasing => 'Purchasing';

  @override
  String get accountPartRequests => 'Part requests';

  @override
  String get accountSavedParts => 'Saved parts';

  @override
  String get accountMyVehicles => 'My vehicles';

  @override
  String get accountSavedVehicles => 'Saved vehicles';

  @override
  String get accountInvoices => 'Invoices';

  @override
  String get accountQuickReorder => 'Quick reorder';

  @override
  String get accountForBusinesses => 'For businesses';

  @override
  String get accountSupport => 'Help & information';

  @override
  String get accountSettingsSupport => 'Settings & support';

  @override
  String get accountHelp => 'Help & support';

  @override
  String get accountTerms => 'Terms of Service';

  @override
  String get accountPrivacyPolicy => 'Privacy Policy';

  @override
  String get accountAbout => 'About Thriio';

  @override
  String get accountMyAccount => 'My account';

  @override
  String get accountPersonalInfo => 'Personal information';

  @override
  String get accountSavedAddresses => 'Saved addresses';

  @override
  String get accountBusinessManagement => 'Business management';

  @override
  String get accountWorkshopInfo => 'Workshop information';

  @override
  String get accountRepresentative => 'Representative details';

  @override
  String get accountRegistrationVat => 'Business registration & VAT';

  @override
  String get accountBillingDelivery => 'Billing & delivery addresses';

  @override
  String get accountNotificationPrefs => 'Notification preferences';

  @override
  String get accountPrivacySecurity => 'Privacy & security';

  @override
  String get accountEditProfile => 'Edit profile';

  @override
  String get accountTypePersonal => 'Personal account';

  @override
  String get accountTypeWorkshop => 'Workshop buyer';

  @override
  String get accountTypeSeller => 'Seller account';

  @override
  String get accountSignIn => 'Sign in';

  @override
  String get accountSignInPrompt => 'Sign in to unlock your experience';

  @override
  String get accountAllOrders => 'All';

  @override
  String get accountNotProvided => 'Not provided';

  @override
  String get accountTryAgain => 'Try again';

  @override
  String get authSessionExpired =>
      'Your session has ended. Please log in again.';

  @override
  String get accountProfileSaved => 'Your profile has been updated.';

  @override
  String get accountNameRequired => 'Enter your full name';

  @override
  String get accountEmailLocked =>
      'This is the email you log in with, so it can’t be changed here.';

  @override
  String get accountSaveChanges => 'Save changes';

  @override
  String get accountPhone => 'Phone number';

  @override
  String get accountWorkshopName => 'Workshop name';

  @override
  String get accountCompanyNumber => 'SIRET / company number';

  @override
  String get accountVatNumber => 'VAT number';

  @override
  String get accountAddress => 'Address';

  @override
  String get accountBillingAddress => 'Billing address';

  @override
  String get accountDeliveryAddress => 'Delivery address';

  @override
  String get accountEmptyOrders =>
      'You haven’t placed any orders yet. They’ll appear here.';

  @override
  String get accountEmptyToPay => 'No orders waiting for payment.';

  @override
  String get accountEmptyToShip => 'No orders waiting to be shipped.';

  @override
  String get accountEmptyShipped => 'No orders on their way right now.';

  @override
  String get accountEmptyToReview => 'No orders waiting for your review.';

  @override
  String get accountEmptyReturns => 'You have no returns.';

  @override
  String get accountEmptyInvoices =>
      'No invoices yet. They’ll appear here after your first order.';

  @override
  String get accountEmptyQuickReorder =>
      'Parts you’ve bought before will appear here, so you can order them again in one tap.';

  @override
  String get accountEmptyVehicles =>
      'No saved vehicles yet. Saved vehicles make it faster to find parts that fit.';

  @override
  String get accountEmptySavedParts =>
      'No saved parts yet. Parts you save will appear here.';

  @override
  String get accountEmptyRequests => 'You haven’t requested any parts yet.';

  @override
  String get accountEmptyAddresses => 'No saved addresses yet.';

  @override
  String get accountLegalPending =>
      'This document is being prepared and will be published here before Thriio launches.';

  @override
  String get accountNotifyOrders => 'Order updates';

  @override
  String get accountNotifyOrdersBody =>
      'Payment, shipping and delivery of your orders';

  @override
  String get accountNotifyRequests => 'Part requests';

  @override
  String get accountNotifyRequestsBody =>
      'Replies to the parts you’ve requested';

  @override
  String get accountNotifyOffers => 'Offers and news';

  @override
  String get accountNotifyOffersBody =>
      'Discounts and new features from Thriio';

  @override
  String get accountSignInSecurity => 'Sign-in and security';

  @override
  String get accountSignInMethod => 'How you log in';

  @override
  String get accountSignInMethodBody =>
      'With a one-time code sent to your email, or with Google. Thriio has no password to steal or forget.';

  @override
  String get accountYourData => 'Your data';

  @override
  String get accountWhatWeStore => 'What Thriio stores';

  @override
  String get accountWhatWeStoreBody =>
      'Your name, email and phone number. For workshops, also the business name, company and VAT numbers, and addresses.';

  @override
  String get accountYourRights => 'Your rights';

  @override
  String get accountYourRightsBody =>
      'Under the GDPR you can ask to see, correct, export or delete your personal data.';

  @override
  String get accountAboutBody =>
      'Thriio is a marketplace for vehicle parts. It helps workshops and drivers find the right part and connects them with sellers.';

  @override
  String get helpLoginQ => 'How do I log in?';

  @override
  String get helpLoginA =>
      'Enter your email and we’ll send you a 6-digit code. You can also use Google. There is no password.';

  @override
  String get helpCodeQ => 'I didn’t receive my code';

  @override
  String get helpCodeA =>
      'Check your spam folder and that the email address is right. You can ask for a new code after 2 minutes. A code is valid for 5 minutes.';

  @override
  String get helpProfileQ => 'How do I change my name or phone number?';

  @override
  String get helpProfileA =>
      'Open the Account tab and tap Manage profile, then Representative details. On a personal account, tap Edit profile.';

  @override
  String get helpLanguageQ => 'How do I change the language?';

  @override
  String get helpLanguageA =>
      'Tap the EN or FR button at the top of the Home or Account tab.';

  @override
  String get helpSiretQ => 'Why does it say my SIRET is already registered?';

  @override
  String get helpSiretA =>
      'Each workshop location can have one Thriio account. Check the number, or log in with the email that was used to register it.';

  @override
  String get accountManageProfile => 'Manage profile';

  @override
  String get accountBusinessDetails => 'Business details';

  @override
  String get accountAddresses => 'Addresses';

  @override
  String get accountEmailVerified => 'Verified email';

  @override
  String get accountChangesSaved => 'Your changes have been saved.';

  @override
  String get accountCountryLocked =>
      'The country is set when the workshop is registered.';

  @override
  String get accountNoWorkshop => 'This account has no workshop details.';

  @override
  String get authAccountNotFound =>
      'This email isn\'t registered. Check the address, or create an account from the Account tab.';
}
