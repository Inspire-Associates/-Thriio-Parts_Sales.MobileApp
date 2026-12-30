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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cart, $count items',
      one: 'Cart, 1 item',
    );
    return '$_temp0';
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
  String get partConditionRefurbished => 'Refurbished';

  @override
  String get partDetailsTitle => 'Part details';

  @override
  String get partFits => 'Fits';

  @override
  String partYearsFrom(String year) {
    return 'From $year';
  }

  @override
  String partYearsRange(String from, String to) {
    return '$from to $to';
  }

  @override
  String get partFitmentNote =>
      'Compatibility is given by the seller. Check the OEM number on your old part before ordering.';

  @override
  String get partOemNumber => 'OEM number';

  @override
  String get partCopyOem => 'Copy the OEM number';

  @override
  String get partOemCopied => 'OEM number copied';

  @override
  String get partDescription => 'Description';

  @override
  String get partCategory => 'Category';

  @override
  String get partSeller => 'Seller';

  @override
  String get partSellerVerifiedBody => 'Business checked by Thriio';

  @override
  String get partInCart => 'In cart';

  @override
  String get partNotFoundTitle => 'This part is no longer available';

  @override
  String get partNotFoundBody =>
      'It may have been sold. Search for another one.';

  @override
  String get partLoadError =>
      'This part could not be loaded. Check your connection and try again.';

  @override
  String partPhoto(int index, int total) {
    return 'Photo $index of $total';
  }

  @override
  String get searchSuggestionFill => 'Put in the search box';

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
  String get loginSubtitle =>
      'Log in with your email, then your password or a code.';

  @override
  String get loginContinue => 'Continue';

  @override
  String get loginEmailHelp =>
      'If you\'ve created a password we\'ll ask for it; otherwise we\'ll email you a 4-digit code.';

  @override
  String get codeTitle => 'Verify Your Email';

  @override
  String get codeFieldLabel => '4-digit code';

  @override
  String get codeVerify => 'Verify Email';

  @override
  String get codeResend => 'Resend Code';

  @override
  String get codeResent => 'A new code is on its way.';

  @override
  String get codeChangeEmail => 'Change Email Address';

  @override
  String get codeRequired => 'Enter the 4-digit code';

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
  String get codeSentTo => 'We\'ve sent a 4-digit verification code to';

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
  String get vatLabel => 'VAT number';

  @override
  String get vatHint => 'e.g. FR44732829320';

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get fullNameHint => 'Enter your full name';

  @override
  String get emailAddressLabel => 'Email address';

  @override
  String get phoneLabel => 'Phone number';

  @override
  String get phoneHint => 'e.g. +33 6 12 34 56 78';

  @override
  String get phoneInvalid => 'Enter a valid phone number';

  @override
  String get countryLabel => 'Country / Region';

  @override
  String get addressLine1Label => 'Street address';

  @override
  String get addressLine1Hint => 'Start typing the street, e.g. Rue de la Paix';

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
      'This email is already registered. Log in instead, or use a different email.';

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
  String get registrationNumberAlreadyUsed =>
      'A seller with this SIRET / registration number has already applied. Check the number, or log in to the existing seller account.';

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
  String get accountProfileSentForApproval =>
      'Sent to the Thriio team for approval. We will tell you here and by email when it is decided.';

  @override
  String get accountProfilePending =>
      'A change to your name or phone number is waiting for approval. Your details stay the same until then.';

  @override
  String get profileNameApproved => 'Your name is updated';

  @override
  String get profilePhoneApproved => 'Your phone number is updated';

  @override
  String get profileBothApproved => 'Your name and phone number are updated';

  @override
  String get profileNameRefused => 'Your name was not updated';

  @override
  String get profilePhoneRefused => 'Your phone number was not updated';

  @override
  String get profileBothRefused =>
      'Your name and phone number were not updated';

  @override
  String get profileChangeApprovedBody =>
      'The Thriio team approved your change.';

  @override
  String get profileChangeRefusedBody =>
      'The Thriio team refused your change. Your details stay the same.';

  @override
  String profileNewName(String name) {
    return 'New name: $name';
  }

  @override
  String profileNewPhone(String phone) {
    return 'New phone number: $phone';
  }

  @override
  String profileChangeReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get profileChangeOk => 'OK';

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
      'With your password if you\'ve created one, a one-time code sent to your email, or Google.';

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
      'Enter your email and tap Continue. If you\'ve created a password, enter it; otherwise we\'ll send you a 4-digit code. You can also use Google. Create or reset a password in Manage profile.';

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

  @override
  String get legalDraftNotice =>
      'Draft. This text is waiting for legal review and will change before Thriio launches.';

  @override
  String get photoProfile => 'Profile photo';

  @override
  String get photoWorkshopLogo => 'Workshop logo';

  @override
  String get photoTake => 'Take a photo';

  @override
  String get photoChoose => 'Choose from gallery';

  @override
  String get photoUploadFile => 'Upload a file';

  @override
  String get photoRemove => 'Remove photo';

  @override
  String get photoSaved => 'Photo saved';

  @override
  String get photoRemoved => 'Photo removed';

  @override
  String get photoInvalid =>
      'Choose a JPG, PNG, WebP or HEIC photo under 8 MB.';

  @override
  String get photoNeedsServer =>
      'Photos need the Thriio server. Run the app with dev.json.';

  @override
  String get photoNoAccess =>
      'Allow access to the camera or your photos in Settings, then try again.';

  @override
  String get cartSellerNotAllowed =>
      'Seller accounts can’t buy parts. Use a personal or workshop account.';

  @override
  String get sellerRegTitle => 'Garage Registration';

  @override
  String get sellerRegSubtitle =>
      'Register your garage / business and start selling on Thriio.';

  @override
  String get sellerStepDetails => 'Business Details';

  @override
  String get sellerStepVerification => 'Verification';

  @override
  String get sellerBusinessInfoTitle => 'Business Information';

  @override
  String get sellerBusinessInfoSubtitle =>
      'Tell us about your garage / business.';

  @override
  String get sellerBusinessName => 'Business Name';

  @override
  String get sellerBusinessNameHint => 'e.g. Lyon Auto Garage';

  @override
  String get sellerBusinessType => 'Business Type';

  @override
  String get sellerTypePartsStore => 'Automotive Parts Store';

  @override
  String get sellerTypeGarage => 'Car Service & Parts';

  @override
  String get sellerTypeDismantler => 'Vehicle Dismantler';

  @override
  String get sellerTypeOther => 'Other';

  @override
  String get sellerContactPerson => 'Contact Person';

  @override
  String get sellerBusinessEmail => 'Business Email';

  @override
  String get sellerBusinessPhone => 'Business Phone';

  @override
  String get sellerAddressTitle => 'Business Address';

  @override
  String get sellerAddressSubtitle =>
      'Where is your garage / business located?';

  @override
  String get sellerCountry => 'Country';

  @override
  String get sellerStreet => 'Street Address';

  @override
  String get sellerCity => 'City';

  @override
  String get sellerPostalCode => 'Postal Code';

  @override
  String get sellerSecureTitle => 'Your Information is Secure';

  @override
  String get sellerSecureBody =>
      'We keep your data safe and use it only for verification and account setup.';

  @override
  String get sellerSaveContinue => 'Save & Continue';

  @override
  String get sellerFinishLater => 'Save and finish later';

  @override
  String get sellerSavedForLater =>
      'Saved. Finish your verification any time from the Account tab.';

  @override
  String get sellerAccountExistsBody =>
      'This email already has a Thriio account. Log in with it, or use another email for your business.';

  @override
  String get sellerVerifyTitle => 'Business Verification';

  @override
  String get sellerVerifySubtitle =>
      'Verify your business to start selling securely on Thriio.';

  @override
  String get sellerDetailsCompleted => 'Business Details Completed';

  @override
  String get sellerEditDetails => 'Edit Details';

  @override
  String get sellerTaxTitle => 'Registration & Tax Details';

  @override
  String get sellerRegistrationNumber => 'Business Registration Number';

  @override
  String get sellerRegistrationHintFr => 'SIRET (14 digits)';

  @override
  String get sellerRegistrationHint => 'e.g. BR/JA/2022/01567';

  @override
  String get sellerRegistrationInvalidFr => 'Enter the 14-digit SIRET number.';

  @override
  String get sellerTaxStatus => 'Tax Registration Status';

  @override
  String get sellerVatRegistered => 'VAT Registered';

  @override
  String get sellerNotVatRegistered => 'Not VAT Registered';

  @override
  String get sellerVatNumber => 'VAT Number';

  @override
  String get sellerVatNumberHint => 'e.g. FR44732829320';

  @override
  String get sellerDocsTitle => 'Verification Documents';

  @override
  String get sellerDocsSubtitle =>
      'Upload the required documents to verify your business. (PDF, JPG, PNG)';

  @override
  String get sellerDocBusinessReg => 'Business Registration Certificate';

  @override
  String get sellerDocBusinessRegHint =>
      'Company / Business registration proof';

  @override
  String get sellerDocTax => 'VAT / Tax Certificate';

  @override
  String get sellerDocTaxHint => 'VAT registration or tax document';

  @override
  String get sellerDocId => 'Authorized Representative ID';

  @override
  String get sellerDocIdHint => 'Owner\'s ID or authorized person ID';

  @override
  String get sellerUpload => 'Upload';

  @override
  String get sellerUploaded => 'Uploaded';

  @override
  String get sellerViewDocument => 'View document';

  @override
  String get sellerDeleteDocument => 'Delete document';

  @override
  String get sellerDeleteConfirm =>
      'Remove this document? You can upload another one afterwards.';

  @override
  String get sellerDelete => 'Delete';

  @override
  String get sellerCancel => 'Cancel';

  @override
  String get sellerConfirmText =>
      'I confirm that the information provided is accurate and complete, and I agree to the';

  @override
  String get sellerTermsLink => 'Thriio Seller Terms and Conditions';

  @override
  String get sellerConfirmRequired => 'Please confirm to continue.';

  @override
  String get sellerSubmit => 'Submit for Verification';

  @override
  String get sellerSubmitted =>
      'Application submitted. We\'ll let you know once it\'s reviewed.';

  @override
  String get sellerDocsFooter =>
      'Your documents are stored privately and only used for verification.';

  @override
  String get sellerFileInvalid => 'Choose a PDF, JPG or PNG file.';

  @override
  String get sellerFileTooLarge => 'This file is larger than 10 MB.';

  @override
  String get sellerDocumentsMissing =>
      'Upload all three documents before submitting.';

  @override
  String get sellerDocumentsRejected =>
      'Upload a new copy of each refused document before submitting.';

  @override
  String get sellerApplicationLocked =>
      'Your application is being reviewed and can\'t be changed now.';

  @override
  String get sellerViewNeedsServer =>
      'Documents can only be opened when the app is connected to the Thriio server.';

  @override
  String get sellerStatusTitle => 'Verification Status';

  @override
  String get sellerStatusSubtitle =>
      'Check your business verification progress and requirements.';

  @override
  String sellerApplicationId(String id) {
    return 'Application ID: $id';
  }

  @override
  String get sellerChipDraft => 'Not submitted';

  @override
  String get sellerChipUnderReview => 'Under Review';

  @override
  String get sellerChipVerified => 'Verified';

  @override
  String get sellerChipRejected => 'Action needed';

  @override
  String get sellerTimelineSubmitted => 'Submitted';

  @override
  String get sellerTimelineReview => 'Under Review';

  @override
  String get sellerTimelineVerified => 'Verified';

  @override
  String get sellerTimelineInProgress => 'In progress';

  @override
  String get sellerBannerReviewTitle => 'Your Application is Under Review';

  @override
  String get sellerBannerReviewBody =>
      'Our team is reviewing your submitted business information and documents. We will notify you once the verification is complete.';

  @override
  String get sellerBannerVerifiedTitle => 'Your Business is Verified';

  @override
  String get sellerBannerVerifiedBody =>
      'Congratulations! You can now start selling on Thriio.';

  @override
  String get sellerBannerRejectedTitle => 'Your Application Needs Changes';

  @override
  String get sellerBannerRejectedBody =>
      'Some information or documents could not be verified. Please update them and submit again.';

  @override
  String get sellerBannerDraftTitle => 'Your Application is Not Submitted Yet';

  @override
  String get sellerBannerDraftBody =>
      'Add your registration details and documents, then submit them for verification.';

  @override
  String get sellerUpdateApplication => 'Update application';

  @override
  String get sellerSubmittedDocs => 'Submitted Documents';

  @override
  String get sellerDocPending => 'Pending';

  @override
  String get sellerDocApproved => 'Approved';

  @override
  String get sellerDocRejected => 'Rejected';

  @override
  String get sellerBackHome => 'Back to Home';

  @override
  String get sellerNeedHelp => 'Need assistance?';

  @override
  String get sellerContactSupport => 'Contact Thriio Support';

  @override
  String get sellerAccountVerification => 'Seller verification';

  @override
  String get sellerLoadError => 'We couldn\'t load your seller application.';

  @override
  String get sellerRetry => 'Try again';

  @override
  String get cartTitle => 'Shopping Cart';

  @override
  String get cartSubtotal => 'Subtotal';

  @override
  String get cartPaymentLater =>
      'Payment is not taken in the app yet: the seller will contact you to arrange it.';

  @override
  String get cartCheckout => 'Checkout';

  @override
  String get cartEmpty => 'Your cart is empty';

  @override
  String get cartBrowse => 'Browse parts';

  @override
  String get cartDecrease => 'Decrease quantity';

  @override
  String get cartIncrease => 'Increase quantity';

  @override
  String get cartRemove => 'Remove from cart';

  @override
  String get cartRemoveConfirm => 'Are you sure you want to remove this item?';

  @override
  String get cartRemoveAction => 'Remove';

  @override
  String cartQuantity(int count) {
    return 'Quantity $count';
  }

  @override
  String get checkoutTitle => 'Checkout';

  @override
  String get checkoutEmailTitle => 'Your email';

  @override
  String get checkoutEmailSubtitle =>
      'We\'ll send you a 4-digit code. Next time, the same email logs you back in with your addresses and orders.';

  @override
  String get checkoutContinue => 'Continue';

  @override
  String get checkoutWorkshopTitle => 'Buying for a workshop?';

  @override
  String get checkoutWorkshopBody =>
      'Workshops register first, then log in with their workshop account.';

  @override
  String get checkoutWelcomeBack => 'Welcome back! You\'re logged in.';

  @override
  String get checkoutAddressTitle => 'Delivery details';

  @override
  String checkoutAddressSubtitleNew(String email) {
    return 'Where should we deliver? This creates your account for $email.';
  }

  @override
  String get checkoutAddressSubtitle =>
      'Your addresses are saved for your next orders.';

  @override
  String get checkoutRecipient => 'Full name';

  @override
  String get checkoutDeliveryAddress => 'Delivery address';

  @override
  String get checkoutBillingSame => 'Billing address is the same';

  @override
  String get checkoutBillingAddress => 'Billing address';

  @override
  String get checkoutSaveAddress => 'Continue to review';

  @override
  String get checkoutAccountCreated => 'Account created. You\'re logged in.';

  @override
  String checkoutSignedInAs(String name, String email) {
    return 'Ordering as $name ($email)';
  }

  @override
  String get checkoutItems => 'Items';

  @override
  String get checkoutTotal => 'Total';

  @override
  String get checkoutChange => 'Change';

  @override
  String get checkoutWorkshopAddressHint =>
      'Workshop addresses can be changed in Account > Workshop details.';

  @override
  String get checkoutPlaceOrder => 'Place order';

  @override
  String checkoutOrderPlaced(String number) {
    return 'Order $number placed. You\'ll find it in My Orders.';
  }

  @override
  String get checkoutPartUnavailable =>
      'A part in your cart is no longer available.';

  @override
  String get checkoutAddressRequired => 'Add a delivery address first.';

  @override
  String get ordersGuest => 'Log in to see your orders.';

  @override
  String get orderStatusPlaced => 'Placed';

  @override
  String get orderStatusConfirmed => 'Confirmed';

  @override
  String get orderStatusShipped => 'Shipped';

  @override
  String get orderStatusDelivered => 'Delivered';

  @override
  String get orderStatusCancelled => 'Cancelled';

  @override
  String orderDeliverTo(String address) {
    return 'Deliver to: $address';
  }

  @override
  String orderItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get sellerOptional => '(optional)';

  @override
  String get loginPasswordTitle => 'Enter your password';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get passwordRequired => 'Enter your password';

  @override
  String get passwordShow => 'Show password';

  @override
  String get passwordHide => 'Hide password';

  @override
  String get loginWithPassword => 'Log In';

  @override
  String get loginUseCodeInstead => 'Email me a code instead';

  @override
  String get forgotPasswordLink => 'Forgot password?';

  @override
  String get invalidCredentials =>
      'Wrong password. Try again, or use Forgot password.';

  @override
  String get wrongCurrentPassword => 'Your current password is wrong.';

  @override
  String get forgotTitle => 'Forgot Password?';

  @override
  String get forgotSubtitle =>
      'No worries! Enter your email address and we\'ll send you a code to reset your password.';

  @override
  String get forgotEmailHint => 'Enter your registered email address';

  @override
  String get forgotSend => 'Send Reset Code';

  @override
  String get forgotInfo =>
      'We\'ll send a 4-digit reset code to your email. Please check your inbox (and spam folder).';

  @override
  String get backToLogin => 'Back to Log In';

  @override
  String get resetCodeTitle => 'Enter the reset code';

  @override
  String get createPasswordTitle => 'Create New Password';

  @override
  String get createPasswordSubtitle =>
      'Set a strong new password for your account.';

  @override
  String get changePasswordTitle => 'Change Password';

  @override
  String get currentPasswordLabel => 'Current Password';

  @override
  String get currentPasswordHint => 'Enter your current password';

  @override
  String get newPasswordLabel => 'New Password';

  @override
  String get newPasswordHint => 'Enter new password';

  @override
  String get confirmPasswordLabel => 'Confirm Password';

  @override
  String get confirmPasswordHint => 'Re-enter new password';

  @override
  String get passwordsDontMatch => 'The passwords don\'t match';

  @override
  String get passwordTooWeak => 'Meet every rule below';

  @override
  String get passwordStrength => 'Password Strength:';

  @override
  String get passwordStrengthWeak => 'Weak';

  @override
  String get passwordStrengthFair => 'Fair';

  @override
  String get passwordStrengthGood => 'Good';

  @override
  String get passwordStrengthStrong => 'Strong';

  @override
  String get passwordRuleLength => '8+ characters';

  @override
  String get passwordRuleUpper => 'Uppercase letter (A–Z)';

  @override
  String get passwordRuleLower => 'Lowercase letter (a–z)';

  @override
  String get passwordRuleNumber => 'Number (0–9)';

  @override
  String get passwordRuleSpecial => 'Special character (!@#\$%^)';

  @override
  String get updatePassword => 'Update Password';

  @override
  String get passwordCreated => 'Password created. You can now log in with it.';

  @override
  String get passwordUpdated => 'Password updated';

  @override
  String get passwordResetDone => 'Password reset. You\'re logged in.';

  @override
  String get manageCreatePassword => 'Create password';

  @override
  String get manageCreatePasswordSubtitle =>
      'Log in with your email and a password';

  @override
  String get manageChangePassword => 'Change password';

  @override
  String get manageChangePasswordSubtitle => 'Needs your current password';

  @override
  String get manageForgotPassword => 'Forgot password';

  @override
  String get manageForgotPasswordSubtitle =>
      'Reset it with a code sent to your email';

  @override
  String get streetNumberLabel => 'Street number';

  @override
  String get streetNumberHint => 'e.g. 12';

  @override
  String get streetNumberInvalid => 'Enter a number, e.g. 12 or 12 bis';

  @override
  String get postalCodeCityMismatch =>
      'This postal code doesn\'t match the city';

  @override
  String get vatRequired => 'Enter the VAT number';

  @override
  String get vatInvalid => 'Enter a valid VAT number, e.g. FR44732829320';

  @override
  String phoneInvalidCountry(String country, String code, String example) {
    return 'Enter a valid number ($country, $code), e.g. $example';
  }

  @override
  String get phoneCountryCode => 'Country code';

  @override
  String get phoneRequired => 'Enter a phone number';

  @override
  String get passwordTooManyAttempts =>
      'Too many wrong passwords. Wait 15 minutes, or reset your password.';

  @override
  String get accountPasswordSection => 'Password & login';

  @override
  String get accountRegistrationLocked =>
      'The SIRET / company number and VAT number are verified at registration and can\'t be changed. If they are wrong, contact support.';

  @override
  String get resetVerifyTitle => 'Check your email';

  @override
  String get resetVerifySubtitle =>
      'Enter the 4-digit code we sent you. You\'ll choose your new password next.';

  @override
  String get resetVerifyButton => 'Verify Code';

  @override
  String get authorizedIdLabel => 'Authorized person ID';

  @override
  String get authorizedIdHint =>
      'ID card or passport of the owner or an authorized person. PDF, JPG or PNG, max 10 MB.';

  @override
  String get authorizedIdUpload => 'Upload';

  @override
  String get authorizedIdReplace => 'Replace';

  @override
  String get authorizedIdMissing =>
      'Upload the ID of the owner or an authorized person.';

  @override
  String get authorizedIdRequired =>
      'The authorized person ID is required. Upload it and try again.';

  @override
  String get authorizedIdUploaded => 'ID uploaded';

  @override
  String get authorizedIdSaved => 'Your ID has been updated.';

  @override
  String get authorizedIdAddLater =>
      'No ID on file yet. Upload it so we can verify your workshop.';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get categoriesSubtitle => 'Browse by automotive part categories';

  @override
  String get categoriesSearchHint => 'Search category, part or brand...';

  @override
  String categoriesNoMatch(String query) {
    return 'No category matches “$query”. Search all parts instead.';
  }

  @override
  String get categoriesSearchAll => 'Search all parts';

  @override
  String categoryItemCount(String count) {
    return '$count+ items';
  }

  @override
  String get categoryCooling => 'Cooling System';

  @override
  String get categoryTransmission => 'Transmission';

  @override
  String get categoryExhaust => 'Exhaust System';

  @override
  String get categoryInterior => 'Interior Parts';

  @override
  String get categoryAccessories => 'Accessories';

  @override
  String get categoryOilsFluids => 'Oils & Fluids';

  @override
  String get categoryAcHeating => 'AC & Heating';

  @override
  String get categoryAll => 'All Categories';

  @override
  String get categoryAllSubtitle => 'View everything';

  @override
  String get cartView => 'View cart';

  @override
  String get cartGuestNote =>
      'Your cart is kept on this phone. At checkout you sign in with your email, and it stays in your cart.';

  @override
  String partSaved(String name) {
    return '$name saved to favourites';
  }

  @override
  String partUnsaved(String name) {
    return '$name removed from favourites';
  }

  @override
  String get savedPartsView => 'View';

  @override
  String get savedPartsNote =>
      'Saved on this phone. They stay when you sign in.';

  @override
  String get savedPartsInCart => 'In cart';

  @override
  String get passwordMissingTag => 'Add your password';

  @override
  String get passwordRecommendedTag => 'Recommended';

  @override
  String get passwordAddAction => 'Add password';

  @override
  String get logoutNoPasswordBody =>
      'You haven\'t added a password yet. To log back in, we\'ll email you a 4-digit code. Add a password now to log in faster next time.';

  @override
  String get vehicleTitle => 'Vehicle Selection';

  @override
  String get vehicleSubtitle =>
      'Select your vehicle details to find the right and compatible parts';

  @override
  String get vehicleMake => 'Make (Brand)';

  @override
  String get vehicleModel => 'Model';

  @override
  String get vehicleYear => 'Year';

  @override
  String get vehicleEngine => 'Engine';

  @override
  String get vehicleVariant => 'Variant';

  @override
  String get vehicleSelect => 'Select';

  @override
  String get vehicleChooseAbove => 'Choose the one above first';

  @override
  String get vehicleSelected => 'Selected Vehicle';

  @override
  String get vehicleFindParts => 'Find Compatible Parts';

  @override
  String get vehicleSavedTitle => 'Your Saved Vehicles';

  @override
  String get vehicleManage => 'Manage Vehicles';

  @override
  String get vehicleSavedEmpty =>
      'Vehicles you choose are saved here for next time.';

  @override
  String get vehicleMain => 'Main vehicle';

  @override
  String get vehicleRemove => 'Remove vehicle';

  @override
  String get vehicleAdd => 'Add a vehicle';

  @override
  String get vehicleChange => 'Change';

  @override
  String get vehicleTapToUse => 'Tap a vehicle to show parts for it.';

  @override
  String get vehicleFuelPetrol => 'Petrol';

  @override
  String get vehicleFuelDiesel => 'Diesel';

  @override
  String get vehicleFuelHybrid => 'Hybrid';

  @override
  String get passwordPromptShort => 'Add a password to log in faster';

  @override
  String get appTagline => 'Right Parts. Smarter Connections.';

  @override
  String get welcomeTaglineLine1 => 'Right Parts.';

  @override
  String get welcomeTaglineLine2 => 'Smarter Connections.';

  @override
  String get welcomeDescription =>
      'Find quality automotive parts, sell with confidence, and connect with trusted experts.';

  @override
  String get welcomeCreateAccount => 'Create an Account';

  @override
  String get welcomeHeroImageLabel => 'Automotive parts and a blue vehicle';

  @override
  String get onboardingIdentifyTitle => 'Identify Parts with AI';

  @override
  String get onboardingIdentifyDescription =>
      'Take a photo, let our AI identify the part, check compatibility and get a price estimate.';

  @override
  String get onboardingIdentifyImageLabel =>
      'AI scanning and identifying a vehicle alternator';

  @override
  String get onboardingFindTitle => 'Find the Right Parts';

  @override
  String get onboardingFindDescription =>
      'Search from a wide range of quality parts from verified sellers and garages.';

  @override
  String get onboardingSellTitle => 'Sell with Confidence';

  @override
  String get onboardingSellDescription =>
      'List your spare parts, manage your inventory and reach more buyers easily.';

  @override
  String get onboardingSellImageLabel =>
      'Automotive seller standing outside a garage';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingGetStarted => 'Get Started';

  @override
  String onboardingPageLabel(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get onboardingVerifiedSeller => 'Verified Seller';

  @override
  String get onboardingSampleProduct => 'Alternator Assembly';

  @override
  String get onboardingAddToCart => 'Add to Cart';

  @override
  String get placeholderRequestsTitle => 'My Part Requests';

  @override
  String get placeholderRegisterTitle => 'Create an Account';

  @override
  String get placeholderBody =>
      'This screen will be developed in the next stage.';

  @override
  String get backToHome => 'Back to Home';

  @override
  String get routeNotFound => 'Page not found';

  @override
  String get routeGoHome => 'Go to Home';

  @override
  String get languageSelectTooltip => 'Select language';

  @override
  String get appLoading => 'Loading...';

  @override
  String vehicleEditing(String name) {
    return 'Editing $name';
  }

  @override
  String get vehicleCancelEdit => 'Cancel editing';

  @override
  String get vehicleSaveChanges => 'Save changes';

  @override
  String get vehicleUpdated => 'Vehicle updated';

  @override
  String get vehicleEdit => 'Edit vehicle';

  @override
  String get vehicleTapToEdit => 'Tap to edit this vehicle';

  @override
  String get myVehiclesTitle => 'My Vehicles';

  @override
  String get myVehiclesSubtitle =>
      'Your saved vehicles for quick and accurate part search';

  @override
  String get myVehiclesAdd => 'Add New Vehicle';

  @override
  String get myVehiclesDefault => 'Default';

  @override
  String get myVehiclesSearch => 'Compatible Search';

  @override
  String get myVehiclesSetDefault => 'Set as default';

  @override
  String get myVehiclesOptions => 'Vehicle options';

  @override
  String get myVehiclesRemoveConfirm => 'Remove this saved vehicle?';

  @override
  String get myVehiclesEmpty =>
      'No saved vehicles yet. Add a vehicle to get started.';

  @override
  String get myVehiclesWhyTitle => 'Why add your vehicle?';

  @override
  String get myVehiclesWhyBody =>
      'Get accurate and compatible parts, faster search results and better recommendations.';

  @override
  String get searchTitle => 'Search Parts';

  @override
  String get searchSubtitle =>
      'Type a part, your vehicle or an OEM number: one search understands all three';

  @override
  String get searchOemHelp =>
      'The OEM number identifies the exact part. It is on the original part, or a dealer can find it from your VIN (field E of the registration certificate).';

  @override
  String get searchClearText => 'Clear search';

  @override
  String get searchHint => 'Part, vehicle or OEM number';

  @override
  String get searchRecentOem => 'OEM number';

  @override
  String get searchRecentWords => 'Search';

  @override
  String searchResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parts',
      one: '1 part',
      zero: 'No parts',
    );
    return '$_temp0';
  }

  @override
  String searchUnderstoodVehicle(String vehicle) {
    return 'For $vehicle';
  }

  @override
  String searchUnderstoodYear(String year) {
    return 'Year $year';
  }

  @override
  String get searchRelaxed =>
      'No part matches every word. These match some of them.';

  @override
  String get searchNoResultsTitle => 'No parts found';

  @override
  String get searchNoResultsBody =>
      'Check the spelling, use fewer words, or search with the OEM number.';

  @override
  String searchNoResultsVehicle(String vehicle) {
    return 'No parts are listed for $vehicle yet. Try a search without the vehicle.';
  }

  @override
  String get searchErrorTitle => 'Search is unavailable';

  @override
  String get searchErrorBody => 'Check your connection and try again.';

  @override
  String get searchRetry => 'Try again';

  @override
  String get searchEditQuery => 'Edit search';

  @override
  String get searchResultsTitle => 'Results';

  @override
  String get searchExamplesTitle => 'Search Examples';

  @override
  String get searchExamplesHint => 'Try these searches';

  @override
  String get searchExampleAlternator => 'alternator for Toyota Corolla';

  @override
  String get searchExampleOil => 'engine oil 5W-30';

  @override
  String searchExampleOem(String number) {
    return 'OEM $number';
  }

  @override
  String get searchExampleBumper => 'front bumper Corolla 2018';

  @override
  String get searchExampleAirFilter => 'air filter for Honda Vezel';

  @override
  String get searchRecentTitle => 'Recent Searches';

  @override
  String get searchClearAll => 'Clear All';

  @override
  String get searchRecentEmpty =>
      'No recent searches yet. Your searches will appear here.';

  @override
  String get searchRemoveRecent => 'Remove this search';

  @override
  String searchRecentParts(String kind) {
    return 'Parts • $kind';
  }

  @override
  String get searchKindAlternator => 'Alternator';

  @override
  String get searchKindOilFilter => 'Oil Filter';

  @override
  String get searchKindLighting => 'Lighting';

  @override
  String get searchKindIgnition => 'Ignition';

  @override
  String get resultsTitle => 'Search Results';

  @override
  String resultsMatching(int count, String query) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matching parts for “$query”',
      one: '1 matching part for “$query”',
      zero: 'No parts for “$query”',
    );
    return '$_temp0';
  }

  @override
  String resultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Results',
      one: '1 Result',
    );
    return '$_temp0';
  }

  @override
  String get resultsVehicleMatched => 'Vehicle Matched';

  @override
  String get resultsVehicleAllParts => 'All parts shown';

  @override
  String get resultsChangeVehicle => 'Change';

  @override
  String get resultsNoVehicleTitle => 'Which vehicle is it for?';

  @override
  String get resultsNoVehicleBody => 'Add it to see the parts that fit.';

  @override
  String get resultsAddVehicle => 'Add';

  @override
  String get resultsFilter => 'Filter';

  @override
  String resultsFilterActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filter, $count active',
      one: 'Filter, 1 active',
    );
    return '$_temp0';
  }

  @override
  String get resultsSortBy => 'Sort by';

  @override
  String get resultsSortNewest => 'Newest';

  @override
  String get resultsSortPriceLow => 'Price: low to high';

  @override
  String get resultsSortPriceHigh => 'Price: high to low';

  @override
  String get resultsFits => 'Fits your vehicle';

  @override
  String get resultsCheckFit => 'Check fitment';

  @override
  String resultsOem(String number) {
    return 'OEM $number';
  }

  @override
  String get resultsVerifiedSeller => 'Verified seller';

  @override
  String get resultsPrevious => 'Previous';

  @override
  String get resultsNext => 'Next';

  @override
  String resultsPage(int page) {
    return 'Page $page';
  }

  @override
  String get resultsNoneFiltered => 'No part matches these filters.';

  @override
  String get resultsClearFilters => 'Clear filters';

  @override
  String get resultsShowAllParts => 'Show all parts';

  @override
  String get filterTitle => 'Filter Results';

  @override
  String get filterSubtitle => 'Narrow down results to find the right part';

  @override
  String get filterPrice => 'Price Range';

  @override
  String get filterMinimum => 'Minimum';

  @override
  String get filterMaximum => 'Maximum';

  @override
  String get filterCondition => 'Condition';

  @override
  String get filterCompatibility => 'Compatibility';

  @override
  String get filterSelected => 'Selected';

  @override
  String filterOnlyFitting(int count) {
    return 'Show only compatible parts ($count)';
  }

  @override
  String filterAllParts(int count) {
    return 'Show all parts ($count)';
  }

  @override
  String get filterNoVehicle =>
      'Add a vehicle to see only the parts that fit it.';

  @override
  String get filterOther => 'Other Filters';

  @override
  String get filterPartType => 'Part Type';

  @override
  String get filterAllTypes => 'All types';

  @override
  String get filterClearAll => 'Clear All';

  @override
  String filterApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Apply Filters ($count)',
      zero: 'No results',
    );
    return '$_temp0';
  }

  @override
  String get resultsInStock => 'In Stock';

  @override
  String resultsDeliveryRange(int min, int max) {
    return '$min–$max days';
  }

  @override
  String resultsDeliveryDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get filterBrand => 'Brand';

  @override
  String get filterAllBrands => 'All Brands';

  @override
  String get partBrand => 'Brand';

  @override
  String get partDelivery => 'Delivery';

  @override
  String get partDeliveryNote =>
      'Working days after the order, as given by the seller.';

  @override
  String get resultsSortRelevance => 'Relevance';

  @override
  String sellerRatingLabel(String rating, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
    );
    return 'Rated $rating out of 5, $_temp0';
  }

  @override
  String reviewStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stars',
      one: '1 star',
    );
    return '$_temp0';
  }

  @override
  String get reviewRateSeller => 'Rate the seller';

  @override
  String reviewTitle(String seller) {
    return 'How was $seller?';
  }

  @override
  String get reviewCommentHint => 'A few words for other buyers (optional)';

  @override
  String get reviewSend => 'Send';

  @override
  String get reviewFailed => 'Your rating wasn\'t sent. Try again.';

  @override
  String get reviewYours => 'Your rating';

  @override
  String orderSoldBy(String seller) {
    return 'Sold by $seller';
  }

  @override
  String get sellerNavDashboard => 'Dashboard';

  @override
  String get sellerNavListings => 'Listings';

  @override
  String get sellerNavAddPart => 'Add part';

  @override
  String get sellerListingsSubtitle =>
      'Manage all your listed parts, check status, update or remove them.';

  @override
  String get sellerListingsFilterAll => 'All';

  @override
  String get sellerListingsEmpty => 'No listings yet';

  @override
  String get sellerListingsEmptyBody =>
      'Add your first part: a title, a few photos, the price and the vehicles it fits.';

  @override
  String get sellerListingsLoadFailed => 'Your listings couldn\'t be loaded.';

  @override
  String get sellerListingsNoPrice => 'No price yet';

  @override
  String get sellerListingsReady => 'Ready to publish';

  @override
  String sellerListingsToFinish(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things to finish',
      one: '1 thing to finish',
    );
    return '$_temp0';
  }

  @override
  String get aiStepPhotos => 'Photos';

  @override
  String get aiStepAnalysis => 'Analysis';

  @override
  String get aiStepReview => 'Review';

  @override
  String get aiStepPackaging => 'Packaging';

  @override
  String get aiStepPublish => 'Publish';

  @override
  String aiStepLabel(int number, int total, String name) {
    return 'Step $number of $total: $name';
  }

  @override
  String get aiAnalysisCancel => 'Cancel Analysis';

  @override
  String aiAnalysisPhotos(int count) {
    return 'Your photos ($count)';
  }

  @override
  String aiFilledTitle(int filled, int total) {
    return '$filled of $total details filled in by AI';
  }

  @override
  String get aiFilledBody => 'Tap any field below to change it.';

  @override
  String get aiResetTitle => 'Go back to the AI details?';

  @override
  String get aiResetBody =>
      'This replaces your changes to the name, brand, OEM number, category, condition and description. Your price, quantity, storage location, photos and vehicles stay.';

  @override
  String get aiResetConfirm => 'Reset';

  @override
  String get aiAnalysisTitle => 'AI Analysis in Progress';

  @override
  String get aiAnalysisBody =>
      'Our AI is analyzing your part details and images in the background.';

  @override
  String get aiAnalysisAnalyzing => 'Analyzing...';

  @override
  String get aiAnalysisStepImages => 'Processing images';

  @override
  String get aiAnalysisStepIdentify => 'Identifying the part';

  @override
  String aiAnalysisStepIdentified(String part) {
    return 'Identifying the part ($part)';
  }

  @override
  String get aiAnalysisStepQuality => 'Checking image quality';

  @override
  String get aiAnalysisStepDetails => 'Verifying part details';

  @override
  String get aiAnalysisStepCatalogue => 'Matching with catalog';

  @override
  String get aiAnalysisDone => 'Done';

  @override
  String get aiAnalysisRunning => 'In progress';

  @override
  String get aiAnalysisWaiting => 'Waiting';

  @override
  String get aiAnalysisWaitTitle => 'Please Wait';

  @override
  String get aiAnalysisWaitBody =>
      'This usually takes a few seconds. We’ll notify you once the analysis is complete.';

  @override
  String get aiAnalysisSamplePart => 'Headlight';

  @override
  String get aiResultsTitle => 'Review Part';

  @override
  String get aiResultsBody =>
      'Check what our AI found, and the vehicles this part fits.';

  @override
  String get aiResultsIdentified => 'Part Identified';

  @override
  String get aiResultsConfidence => 'Confidence:';

  @override
  String aiResultsPhoto(int number) {
    return 'Photo $number';
  }

  @override
  String get aiResultsDetails => 'Detected Details';

  @override
  String get aiResultsOem => 'OEM number';

  @override
  String get aiResultsEditTitle => 'You Can Edit';

  @override
  String get aiResultsEditBody =>
      'Please review the detected details and make changes if needed before listing the part.';

  @override
  String get aiResultsUse => 'Use These Details';

  @override
  String get aiResultsPrice => 'Price';

  @override
  String get aiResultsStorage => 'Storage location';

  @override
  String get aiSampleCategory => 'Headlights';

  @override
  String get aiSampleDescription =>
      'Left headlight assembly for Toyota, in good used condition. OEM number 81170-02E60.';

  @override
  String get aiEditGenerated => 'AI Generated (Editable)';

  @override
  String get aiEditReset => 'Reset to AI Details';

  @override
  String get aiEditDiscard => 'Your changes to these details will be lost.';

  @override
  String get aiSampleTitle => 'Headlight (Left Side)';

  @override
  String get aiSamplePartName => 'Headlight (Left)';

  @override
  String get compatibilityTitle => 'Vehicle Compatibility';

  @override
  String get compatibilityBody =>
      'AI-suggested compatible vehicles for this part based on OEM data and vehicle fitment.';

  @override
  String get compatibilityOem => 'OEM:';

  @override
  String compatibilityVehicles(int count) {
    return 'Compatible Vehicles ($count)';
  }

  @override
  String get compatibilityHighMatch => 'High Match (AI)';

  @override
  String get compatibilityCompatible => 'Compatible';

  @override
  String get compatibilityNoteTitle => 'Note';

  @override
  String get compatibilityNote =>
      'Compatibility is based on OEM and vehicle fitment data. Please confirm with the customer’s vehicle details before selling.';

  @override
  String get compatibilityEdit => 'Edit Compatibility';

  @override
  String get compatibilityContinue => 'Confirm Vehicles';

  @override
  String get compatibilityEditTitle => 'Edit Compatibility';

  @override
  String get compatibilityEditBody =>
      'Tap a vehicle to select it, remove the ones that don’t fit, or add others.';

  @override
  String get compatibilityAdded => 'Added by you';

  @override
  String get compatibilityEmpty =>
      'No vehicles yet. Add the ones this part fits.';

  @override
  String get compatibilitySampleTitle => 'Headlight Assembly (Left Side)';

  @override
  String addPartVehiclesUnmatched(String vehicles) {
    return 'We couldn’t add these automatically: $vehicles. Please add the vehicles yourself.';
  }

  @override
  String get packagingTitle => 'Packaging Information';

  @override
  String get packagingBody =>
      'Add the package size, weight and handling details for safe shipping and delivery.';

  @override
  String get packagingDimensions => 'Package Dimensions';

  @override
  String get packagingDimensionsBody =>
      'Enter the outer package size (after packing).';

  @override
  String get packagingDimensionsInfo =>
      'Measure the outside of the closed box, at its longest, widest and highest points.';

  @override
  String get packagingCm => 'cm';

  @override
  String get packagingInch => 'inch';

  @override
  String get packagingKg => 'kg';

  @override
  String get packagingLength => 'Length';

  @override
  String get packagingWidth => 'Width';

  @override
  String get packagingHeight => 'Height';

  @override
  String get packagingWeightTitle => 'Package Weight';

  @override
  String get packagingWeightBody =>
      'Total weight including the part and packaging.';

  @override
  String get packagingWeight => 'Weight';

  @override
  String get packagingInvalid => 'Enter a number above 0';

  @override
  String get packagingTooLarge => 'Too large';

  @override
  String get packagingRequired => 'Required to sell this part';

  @override
  String get packagingHandling => 'Handling & Packing';

  @override
  String get packagingHandlingBody =>
      'Select the packing and handling options.';

  @override
  String get packagingStandard => 'Standard Packing';

  @override
  String get packagingStandardBody => 'Box + Bubble Wrap';

  @override
  String get packagingFragile => 'Fragile Item';

  @override
  String get packagingFragileBody => 'Extra Protection';

  @override
  String get packagingWater => 'Water Protection';

  @override
  String get packagingWaterBody => 'Moisture Resistant';

  @override
  String get packagingNotes => 'Handling Notes';

  @override
  String get packagingOptional => '(Optional)';

  @override
  String get packagingNotesHint =>
      'e.g. Packed with bubble wrap and a sturdy box. Handle with care.';

  @override
  String get packagingSaveLater => 'Save & Continue Later';

  @override
  String get packagingContinue => 'Continue to Price';

  @override
  String get packagingSaved => 'Saved as a draft in your listings';

  @override
  String get priceTitle => 'Set Your Price';

  @override
  String get priceBody => 'Keep the suggested price or type your own.';

  @override
  String priceCondition(String condition) {
    return 'Condition: $condition';
  }

  @override
  String get priceMarket => 'Market Price Analysis';

  @override
  String get priceLowest => 'Lowest Price';

  @override
  String get priceAverage => 'Average Price';

  @override
  String get priceHighest => 'Highest Price';

  @override
  String get priceSuggested => 'AI Suggested Price';

  @override
  String get priceSuggestedInfo =>
      'This is only a suggestion: you always decide the final price.';

  @override
  String get priceBest => 'Best Price';

  @override
  String priceEstimate(int count) {
    return 'Estimated based on $count similar listings and current market demand.';
  }

  @override
  String priceEstimateCondition(int count, String condition) {
    return 'Estimated based on $count similar listings, part condition ($condition) and current market demand.';
  }

  @override
  String get priceRange => 'Price Range Insight';

  @override
  String get priceLow => 'Low';

  @override
  String get priceHigh => 'High';

  @override
  String get priceRecommended => 'Recommended';

  @override
  String get priceYours => 'Your price';

  @override
  String get priceDragHint => 'Drag the marker to change the price.';

  @override
  String get priceTipTitle => 'Tip';

  @override
  String priceTip(String price) {
    return 'Pricing at $price gives you a higher chance of faster sales with a good return.';
  }

  @override
  String get priceUseSuggested => 'Use Suggested Price';

  @override
  String get priceOwn => 'Your price (€)';

  @override
  String reviewVehicles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fits $count vehicles',
      one: 'Fits 1 vehicle',
      zero: 'No vehicles yet',
    );
    return '$_temp0';
  }

  @override
  String get reviewVehiclesCheck => 'Please check these vehicles';

  @override
  String priceContinue(String price) {
    return 'Continue with $price';
  }

  @override
  String get previewTitle => 'Listing Preview';

  @override
  String get previewBody =>
      'Review your part listing before publishing it to the marketplace.';

  @override
  String get previewOpen => 'Preview Listing';

  @override
  String get previewEdit => 'Edit Listing';

  @override
  String get previewDetails => 'Listing Details';

  @override
  String get previewPartNumber => 'Part Number';

  @override
  String get previewQuantity => 'Quantity';

  @override
  String get previewVehicles => 'Vehicle Compatibility';

  @override
  String previewShowAll(int count) {
    return 'Show all ($count)';
  }

  @override
  String get previewPackaging => 'Packaging & Shipping';

  @override
  String get previewNoPackaging => 'Not added (optional)';

  @override
  String get previewExpand => 'Enlarge photo';

  @override
  String previewPhoto(int number, int count) {
    return 'Photo $number of $count';
  }

  @override
  String get publishAddMissing => 'Add Missing Details';

  @override
  String get publishVehicles => 'Vehicles';

  @override
  String get publishPhotos => 'Photos';

  @override
  String publishMissing(String fields) {
    return 'Still needed: $fields.';
  }

  @override
  String publishUnmatched(String vehicles) {
    return 'Not in our catalogue yet, so not included: $vehicles.';
  }

  @override
  String get addPartAiTab => 'AI mode';

  @override
  String get addPartManualTab => 'Manual';

  @override
  String get addPartDiscardBody =>
      'The photos and details you added will be lost.';

  @override
  String get addPartManualTitle => 'Manual Part Entry';

  @override
  String get addPartManualBody =>
      'Create a new listing by entering the part details yourself, without AI.';

  @override
  String get addPartSaveDraft => 'Save as Draft';

  @override
  String get addPartDraftInvalid =>
      'Add a part name and correct the highlighted fields to save the draft.';

  @override
  String get addPartTitle => 'Add new part';

  @override
  String get addPartBody =>
      'List a new auto part in your store and reach more buyers on Thriio.';

  @override
  String get addPartInfoSection => 'Part information';

  @override
  String get addPartNameLabel => 'Part name';

  @override
  String get addPartChoose => 'Choose';

  @override
  String get addPartPricingSection => 'Pricing';

  @override
  String get addPartDetailsSection => 'Product details';

  @override
  String get addPartImagesSection => 'Product images';

  @override
  String addPartImagesHint(int max) {
    return 'Upload clear photos of the part (max $max). The first one is the cover.';
  }

  @override
  String get addPartSubmit => 'Publish Listing';

  @override
  String addPartSavedAsDraft(String reason) {
    return 'Saved as a draft. $reason';
  }

  @override
  String get listingStatusDraft => 'Draft';

  @override
  String get listingStatusPublished => 'Live';

  @override
  String get listingStatusReserved => 'Reserved';

  @override
  String get listingStatusSold => 'Sold';

  @override
  String get listingStatusArchived => 'Archived';

  @override
  String get listingConditionNew => 'New';

  @override
  String get listingConditionUsed => 'Used';

  @override
  String get listingConditionRefurbished => 'Refurbished';

  @override
  String get listingViewTitle => 'Listing';

  @override
  String get listingTitleLabel => 'Title';

  @override
  String get listingTitleHint => 'e.g. Alternator Valeo – Peugeot 208';

  @override
  String listingTooShort(int min) {
    return 'At least $min characters';
  }

  @override
  String get listingPhotoCover => 'Cover';

  @override
  String get listingPhotoAdd => 'Add photos';

  @override
  String get listingPhotoEdit => 'Edit photos';

  @override
  String get listingPhotoCamera => 'Take a photo';

  @override
  String get listingPhotoGallery => 'Choose from the gallery';

  @override
  String get listingPhotoFile => 'Upload a file';

  @override
  String get listingQuantityLabel => 'Stock quantity';

  @override
  String listingQuantityInvalid(int max) {
    return 'From 1 to $max';
  }

  @override
  String listingStockCount(int count) {
    return '$count in stock';
  }

  @override
  String get listingPhotoRemove => 'Remove photo';

  @override
  String get listingCategoryLabel => 'Category';

  @override
  String get listingCategoryPick => 'Choose a category';

  @override
  String get listingCategoryChosen => 'Category chosen';

  @override
  String get listingCategorySearch => 'Search categories';

  @override
  String get listingConditionLabel => 'Condition';

  @override
  String get listingBrandLabel => 'Brand';

  @override
  String get listingBrandHint => 'e.g. Valeo, Bosch';

  @override
  String get listingOemLabel => 'OEM / part number';

  @override
  String get listingOemHint => 'e.g. 27060-0D120';

  @override
  String get listingDescriptionLabel => 'Description';

  @override
  String get listingDescriptionHint =>
      'Condition, mileage, what\'s included, any marks…';

  @override
  String get listingStorageHint => 'e.g. 1st floor - left shelf B2';

  @override
  String listingStorageTooLong(int max) {
    return 'At most $max characters.';
  }

  @override
  String get listingFitmentSection => 'Vehicle compatibility';

  @override
  String get listingFitmentHint =>
      'Add every model it fits: buyers search by vehicle.';

  @override
  String get listingFitmentAdd => 'Add vehicles';

  @override
  String listingFitmentRemove(String vehicle) {
    return 'Remove $vehicle';
  }

  @override
  String get listingPriceSection => 'Price and delivery';

  @override
  String get listingPriceLabel => 'Price (€)';

  @override
  String get listingPriceInvalid => 'Enter a price, e.g. 49.90';

  @override
  String get listingPriceTooHigh => 'At most €100,000';

  @override
  String get listingDeliveryLabel => 'Delivery time (working days)';

  @override
  String get listingDeliveryFrom => 'From';

  @override
  String get listingDeliveryTo => 'To';

  @override
  String listingDeliveryInvalid(int max) {
    return 'From 1 to $max days, the first no more than the second';
  }

  @override
  String get listingRequiredPhoto => 'Add at least one photo';

  @override
  String get listingRequiredCategory => 'Choose a category';

  @override
  String get listingRequiredCondition => 'Choose the condition';

  @override
  String get listingRequiredBrand => 'Enter the brand';

  @override
  String get listingRequiredOem => 'Enter the OEM / part number';

  @override
  String get listingRequiredFitment => 'Add at least one vehicle';

  @override
  String get listingSaveDraft => 'Save draft';

  @override
  String get listingPublish => 'Publish';

  @override
  String get listingSaved => 'Draft saved';

  @override
  String get listingPublished => 'Your part is on sale';

  @override
  String get publishedTitle => 'Listing Published!';

  @override
  String get publishedBody =>
      'Your part has been successfully listed on Thriio Marketplace.';

  @override
  String get publishedLiveBadge => 'Live';

  @override
  String get publishedLive => 'Your listing is now live and visible to buyers.';

  @override
  String get publishedView => 'View Listing';

  @override
  String get publishedAddAnother => 'Add Another Part';

  @override
  String get publishedMyListings => 'Go to My Listings';

  @override
  String get updatedTitle => 'Listing Updated!';

  @override
  String get updatedBody =>
      'Your changes have been saved on Thriio Marketplace.';

  @override
  String get updatedViewHint => 'Check your changes, or edit them there';

  @override
  String get previewSavedBody => 'Your part listing, with all its details.';

  @override
  String get editPartTitle => 'Edit Part Information';

  @override
  String get editPartBodyAi =>
      'Review and correct the AI-generated details of your part.';

  @override
  String get editPartBody => 'Review and correct the details of your part.';

  @override
  String get editPartDetails => 'Part Details';

  @override
  String get editPartBrand => 'Manufacturer / Brand';

  @override
  String get editPartCategory => 'Part category';

  @override
  String get editPartUndo => 'Undo Changes';

  @override
  String get editPartSave => 'Save Changes';

  @override
  String get editPartSaved => 'Changes saved. Your part is on sale.';

  @override
  String editPartOffSale(String reason) {
    return 'Your part is off sale for now and kept as a draft. $reason';
  }

  @override
  String get listingUnpublish => 'Take off sale';

  @override
  String get listingUnpublished => 'Off sale: kept as a draft';

  @override
  String get listingArchive => 'Archive';

  @override
  String get listingArchiveConfirmTitle => 'Archive this listing?';

  @override
  String get listingArchiveConfirmBody =>
      'It goes off sale for good. This can\'t be undone.';

  @override
  String get listingArchived => 'Listing archived';

  @override
  String get listingBannerReserved =>
      'A buyer is paying for this part, so it can\'t be changed now.';

  @override
  String get listingBannerSold => 'Sold. It stays here for your records.';

  @override
  String get listingBannerArchived => 'Archived: off sale for good.';

  @override
  String get listingDiscardTitle => 'Leave without saving?';

  @override
  String get listingDiscardBody => 'Your changes to this draft will be lost.';

  @override
  String get listingDiscard => 'Leave';

  @override
  String get listingKeepEditing => 'Keep editing';

  @override
  String get listingNotVerifiedTitle => 'Verification first';

  @override
  String get listingErrorNotEditable => 'Only a draft can be changed.';

  @override
  String get listingErrorIncomplete =>
      'Complete the highlighted fields to publish.';

  @override
  String get listingErrorNotVerified =>
      'You can publish once your seller account is verified. Your draft is saved.';

  @override
  String listingErrorTooManyPhotos(int max) {
    return 'At most $max photos.';
  }

  @override
  String get listingErrorInvalidImage =>
      'Use a JPG, PNG, WebP or HEIC photo under 8 MB.';

  @override
  String get listingErrorWrongStatus =>
      'This listing changed in the meantime. Pull down to refresh.';

  @override
  String get listingErrorCatalogue =>
      'A category or vehicle is no longer available. Choose another one.';

  @override
  String get listingCatalogueFailed => 'The list couldn\'t be loaded.';

  @override
  String get listingVehiclesTitle => 'Vehicles it fits';

  @override
  String get listingVehiclesSearchMakes => 'Search makes';

  @override
  String listingVehiclesDone(int count) {
    return 'Done ($count)';
  }

  @override
  String listingVehiclesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count models chosen',
      one: '1 model chosen',
    );
    return '$_temp0';
  }

  @override
  String get listingVehiclesSearchModels =>
      'Search a model, generation or year';

  @override
  String get listingVehiclesNoMatch => 'No model matches your search.';

  @override
  String get listingVehiclesNone => 'No models for this make yet.';

  @override
  String get sellerListingsTitle => 'My Inventory';

  @override
  String get inventorySearch => 'Search by part name, OEM or brand…';

  @override
  String get inventoryClearSearch => 'Clear search';

  @override
  String get inventoryFilter => 'Sort and filter';

  @override
  String inventoryCount(String label, int count) {
    return '$label ($count)';
  }

  @override
  String inventoryOem(String number) {
    return 'OEM: $number';
  }

  @override
  String inventoryStock(int count) {
    return 'Stock: $count';
  }

  @override
  String inventorySoldOn(String date) {
    return 'Sold on: $date';
  }

  @override
  String get inventoryRemoveFilter => 'Remove this filter';

  @override
  String get inventoryActions => 'More actions';

  @override
  String get inventoryAdd => 'Add New Listing';

  @override
  String get inventoryNoMatch => 'No parts found';

  @override
  String get inventoryShowAll => 'Show all parts';

  @override
  String get inventorySort => 'Sort by';

  @override
  String get inventorySortNewest => 'Newest';

  @override
  String get inventorySortPriceLow => 'Lowest price';

  @override
  String get inventorySortPriceHigh => 'Highest price';

  @override
  String get inventorySortStock => 'Lowest stock';

  @override
  String get inventoryAnyCondition => 'All';

  @override
  String get inventoryApply => 'Show parts';

  @override
  String get sellerOrdersTitle => 'Orders received';

  @override
  String get sellerNewListingTitle => 'New listing';

  @override
  String get sellerPayoutsTitle => 'Payouts';

  @override
  String get sellerDashTitleLead => 'Seller';

  @override
  String get sellerDashTitleAccent => 'Dashboard';

  @override
  String get sellerDashSubtitle => 'Manage sales, listings and orders.';

  @override
  String get sellerDashVerified => 'Verified seller';

  @override
  String get sellerDashVerificationPending => 'Verification in progress';

  @override
  String get sellerDashVerificationRejected => 'Verification refused';

  @override
  String get sellerDashVerificationDraft => 'Verification to finish';

  @override
  String get sellerDashNotVerifiedBody =>
      'Your parts go on sale once Thriio has verified your business.';

  @override
  String get sellerDashSeeVerification => 'See verification';

  @override
  String get sellerDashTodaySales => 'Today\'s sales';

  @override
  String get sellerDashTotalOrders => 'Total orders';

  @override
  String get sellerDashOnSale => 'Listings on sale';

  @override
  String get sellerDashToShip => 'To ship';

  @override
  String get sellerDashSalesSummary => 'Sales summary';

  @override
  String get sellerDashTotalRevenue => 'Total revenue';

  @override
  String get sellerDashLast7Days => 'Last 7 days';

  @override
  String get sellerDashLast4Weeks => 'Last 4 weeks';

  @override
  String get sellerDashVsYesterday => 'vs. yesterday';

  @override
  String get sellerDashVsPrevious7Days => 'vs. previous 7 days';

  @override
  String get sellerDashVsPrevious4Weeks => 'vs. previous 4 weeks';

  @override
  String sellerDashChartLabel(String period, String total) {
    return 'Sales chart, $period: $total';
  }

  @override
  String get sellerDashListingsOverview => 'Listings overview';

  @override
  String get sellerDashViewListings => 'View listings';

  @override
  String get sellerDashListingsOnSale => 'On sale';

  @override
  String get sellerDashListingsReserved => 'Reserved';

  @override
  String get sellerDashListingsSold => 'Sold';

  @override
  String get sellerDashListingsDrafts => 'Drafts';

  @override
  String get sellerDashRecentOrders => 'Recent orders';

  @override
  String get sellerDashViewAllOrders => 'View all orders';

  @override
  String get sellerDashNoOrders => 'No orders yet. They will appear here.';

  @override
  String get sellerDashAwaitingPayment => 'Awaiting payment';

  @override
  String sellerDashMoreParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count more parts',
      one: '+1 more part',
    );
    return '$_temp0';
  }

  @override
  String get sellerDashQuickActions => 'Quick actions';

  @override
  String get sellerDashAddPart => 'Add a part';

  @override
  String get sellerDashManageListings => 'Manage listings';

  @override
  String get sellerDashTopCategory => 'Top category this week';

  @override
  String sellerDashSoldThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parts sold in 7 days',
      one: '1 part sold in 7 days',
    );
    return '$_temp0';
  }

  @override
  String get sellerDashNoTopCategory => 'No sales this week yet.';

  @override
  String get sellerDashThisWeek => 'This week\'s performance';

  @override
  String get sellerDashVsLastWeek => 'vs. the 7 days before';

  @override
  String get sellerDashNoComparison => 'Not enough sales yet to compare.';

  @override
  String get sellerDashSampleData =>
      'Sample figures: you are not connected to the Thriio API.';

  @override
  String get sellerDashLoadFailed => 'Your dashboard couldn\'t be loaded.';
}
