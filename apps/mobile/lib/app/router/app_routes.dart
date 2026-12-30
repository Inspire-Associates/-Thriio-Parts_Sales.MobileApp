import '../../features/common/auth/domain/entities/auth_user.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/';

  static const String onboarding = '/onboarding';

  static const String welcome = '/welcome';

  static const String login = '/login';

  static const String forgotPassword = '/forgot-password';

  static const String register = '/register';

  // Buyer bottom-navigation tabs
  static const String buyerHome = '/buyer/home';

  static const String buyerSearch = '/buyer/search';

  static const String buyerRequests = '/buyer/requests';

  static const String buyerOrders = '/buyer/orders';

  static const String buyerAccount = '/buyer/account';

  // Buyer screens opened on top of the tabs
  static const String categories = '/buyer/categories';

  static const String categoryParts = '/buyer/category/:categoryId';

  static String categoryPartsFor(String categoryId) =>
      '/buyer/category/$categoryId';

  static const String vehicleSelection = '/buyer/vehicle-selection';

  static const String notifications = '/buyer/notifications';

  static const String cart = '/buyer/cart';

  static const String savedParts = '/buyer/saved-parts';

  static const String checkout = '/buyer/checkout';

  static const String requestPart = '/buyer/request-part';

  static const String partDetails = '/buyer/parts/:partId';

  static String partDetailsFor(String partId) => '/buyer/parts/$partId';

  // Registration
  static const String workshopRegister = '/workshop/register';

  static const String sellerRegister = '/seller/register';

  static const String sellerVerification = '/seller/verification';

  static const String sellerStatus = '/seller/status';

  // Seller tabs, with the seller bottom navigation bar.
  static const String sellerDashboard = '/seller/dashboard';

  static const String sellerListings = '/seller/listings';

  static const String sellerOrders = '/seller/orders';

  static const String sellerAccount = '/seller/account';

  // Opened on top of the seller tabs.
  /// The "+": AI mode and Manual, as tabs.
  static const String sellerAddPart = '/seller/add-part';
  static const String sellerNewListing = '/seller/listings/new';

  /// Photographing a part (camera or gallery). Returns the photos to the caller.
  static const String sellerCapturePhotos = '/seller/capture-photos';
  static const String sellerPhotoUpload = '/seller/photo-upload';
  static const String sellerAiAnalysis = '/seller/ai-analysis';
  static const String sellerAiResults = '/seller/ai-results';
  static const String sellerCompatibility = '/seller/vehicle-compatibility';
  static const String sellerPackaging = '/seller/packaging';
  static const String sellerPriceRecommendation =
      '/seller/price-recommendation';
  static const String sellerListingPreview = '/seller/listing-preview';

  /// One of the seller's listings, to edit; a sold one only to look at. Its
  /// extra, as for the two pages below, is what the AI found: only right after
  /// adding the part with the AI.
  static const String sellerListingPattern = '/seller/listings/:id';
  static String sellerListing(String id) =>
      '/seller/listings/${Uri.encodeComponent(id)}';

  /// "Listing Published!", after adding a part.
  static const String sellerListingPublishedPattern =
      '/seller/listings/:id/published';
  static String sellerListingPublished(String id) =>
      '${sellerListing(id)}/published';

  /// "View Listing": the listing preview of a part that is already on sale.
  static const String sellerListingViewPattern = '/seller/listings/:id/view';
  static String sellerListingView(String id) => '${sellerListing(id)}/view';

  static const String sellerPayouts = '/seller/payouts';

  /// Where an account starts: verified sellers on their dashboard, everyone
  /// else (guests, customers, workshops, sellers not yet verified) on the
  /// marketplace.
  static String homeFor(AuthUser? user) =>
      user?.isVerifiedSeller == true ? sellerDashboard : buyerHome;
}
