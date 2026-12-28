import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show Consumer;
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart' show XFile;

import '../../features/common/auth/domain/entities/auth_user.dart';

import '../../features/buyer/cart/application/cart_controller.dart';
import '../../features/buyer/cart/presentation/screens/cart_screen.dart';
import '../../features/buyer/checkout/presentation/screens/checkout_screen.dart';
import '../../features/buyer/search/presentation/screens/search_parts_screen.dart';
import '../../features/buyer/saved_parts/presentation/screens/saved_parts_screen.dart';
import '../../features/buyer/vehicle_selection/presentation/screens/vehicle_selection_screen.dart';
import '../../features/common/account/presentation/screens/account_screen.dart';
import '../../features/common/account/presentation/screens/details/account_orders_screen.dart';
import '../../features/common/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/common/auth/presentation/screens/login_screen.dart';
import '../../features/common/registration/presentation/screens/workshop_register_screen.dart';
import '../../features/buyer/navigation/buyer_navigation_shell.dart';
import '../../features/common/splash/presentation/screens/splash_screen.dart';
import '../../features/common/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/common/welcome/presentation/screens/welcome_screen.dart';
import '../../features/marketplace/categories/data/part_categories.dart';
import '../../features/marketplace/categories/presentation/screens/categories_screen.dart';
import '../../features/marketplace/home/presentation/screens/marketplace_home_screen.dart';
import '../../features/marketplace/parts/presentation/screens/part_details_screen.dart';
import '../../features/seller/ai_scan/presentation/screens/ai_analysis_screen.dart';
import '../../features/seller/ai_scan/presentation/screens/ai_results_screen.dart';
import '../../features/seller/ai_scan/presentation/screens/ocr_results_screen.dart';
import '../../features/seller/ai_scan/presentation/screens/price_recommendation_screen.dart';
import '../../features/seller/ai_scan/presentation/screens/vehicle_compatibility_screen.dart';
import '../../features/seller/ai_scan/presentation/widgets/ai_top_bar.dart';
import '../../features/seller/ai_scan/domain/ai_identification.dart';
import '../../features/seller/ai_scan/presentation/screens/capture_part_photos_screen.dart';
import '../../features/seller/listings/presentation/ai_add_part_flow.dart';
import '../../features/seller/listings/presentation/screens/part_photo_review_screen.dart';
import '../../features/seller/dashboard/presentation/screens/seller_dashboard_screen.dart';
import '../../features/seller/listings/presentation/screens/listing_editor_screen.dart';
import '../../features/seller/listings/presentation/screens/new_listing_screen.dart';
import '../../features/seller/listings/presentation/screens/seller_listings_screen.dart';
import '../../features/seller/navigation/seller_navigation_shell.dart';
import '../../features/seller/registration/presentation/screens/seller_business_details_screen.dart';
import '../../features/seller/registration/presentation/screens/seller_status_screen.dart';
import '../../features/seller/registration/presentation/screens/seller_verification_screen.dart';
import '../../shared/widgets/branding/app_logo.dart';
import '../../shared/widgets/feedback/app_placeholder_screen.dart';

import '../../l10n/app_localizations.dart';
import 'app_routes.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

/// Creates a simple route for a screen that is not built yet.
GoRoute _placeholderRoute({
  required String path,
  required String name,
  required String Function(AppLocalizations l10n) title,
  required IconData icon,
  bool showHomeButton = true,
}) {
  return GoRoute(
    path: path,
    name: name,
    builder: (context, state) {
      return AppPlaceholderScreen(
        title: title(AppLocalizations.of(context)),
        icon: icon,
        showHomeButton: showHomeButton,
      );
    },
  );
}

/// Seller screens that open before the admin has verified the seller: the
/// registration, its verification and the status page.
const Set<String> _unverifiedSellerPaths = {
  AppRoutes.sellerRegister,
  AppRoutes.sellerVerification,
  AppRoutes.sellerStatus,
};

/// Keeps seller screens for verified sellers. An unverified seller, and so
/// a seller still in registration, is sent to the marketplace instead.
String? _sellerGate(AuthUser? user, String path) {
  if (user == null || user.role != 'SELLER' || user.sellerVerified) return null;
  if (!path.startsWith('/seller/')) return null;
  if (_unverifiedSellerPaths.contains(path)) return null;
  return AppRoutes.buyerHome;
}

GoRouter createAppRouter({required ValueListenable<AuthUser?> currentUser}) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,

    initialLocation: AppRoutes.splash,

    // Checks again whenever the signed-in user changes.
    refreshListenable: currentUser,
    redirect: (context, state) =>
        _sellerGate(currentUser.value, state.matchedLocation),

    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (context, state) {
          return const SplashScreen();
        },
      ),

      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        builder: (context, state) {
          return const OnboardingScreen();
        },
      ),

      // Kept for now, but no longer part of the startup flow.
      GoRoute(
        path: AppRoutes.welcome,
        name: 'welcome',
        builder: (context, state) {
          return const WelcomeScreen();
        },
      ),

      // =====================================================
      // Buyer tabs with the bottom navigation bar
      // =====================================================
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return BuyerNavigationShell(navigationShell: navigationShell);
        },

        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.buyerHome,
                name: 'buyerHome',
                builder: (context, state) {
                  return const MarketplaceHomeScreen();
                },
              ),
            ],
          ),

          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.buyerSearch,
                name: 'buyerSearch',
                builder: (_, _) => const SearchPartsScreen(),
              ),
            ],
          ),

          StatefulShellBranch(
            routes: [
              _placeholderRoute(
                path: AppRoutes.buyerRequests,
                name: 'buyerRequests',
                title: (l10n) => l10n.placeholderRequestsTitle,
                icon: Icons.send_rounded,
                showHomeButton: false,
              ),
            ],
          ),

          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.buyerOrders,
                name: 'buyerOrders',
                builder: (context, state) => AccountOrdersScreen(
                  title: AppLocalizations.of(context).accountMyOrders,
                ),
              ),
            ],
          ),

          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.buyerAccount,
                name: 'buyerAccount',
                builder: (context, state) => const AccountScreen(),
              ),
            ],
          ),
        ],
      ),

      // =====================================================
      // Seller tabs with the seller bottom navigation bar
      // =====================================================
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return SellerNavigationShell(navigationShell: navigationShell);
        },

        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.sellerDashboard,
                name: 'sellerDashboard',
                builder: (context, state) => const SellerDashboardScreen(),
              ),
            ],
          ),

          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.sellerListings,
                name: 'sellerListings',
                builder: (context, state) => const SellerListingsScreen(),
              ),
            ],
          ),

          // Orders are the next seller screen to build.
          StatefulShellBranch(
            routes: [
              _placeholderRoute(
                path: AppRoutes.sellerOrders,
                name: 'sellerOrders',
                title: (l10n) => l10n.sellerOrdersTitle,
                icon: Icons.shopping_cart_rounded,
                showHomeButton: false,
              ),
            ],
          ),

          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.sellerAccount,
                name: 'sellerAccount',
                builder: (context, state) => const AccountScreen(),
              ),
            ],
          ),
        ],
      ),

      // On top of the seller tabs. "new" comes before ":id".
      GoRoute(
        path: AppRoutes.sellerNewListing,
        name: 'sellerNewListing',
        builder: (context, state) =>
            NewListingScreen(prefill: state.extra as NewListingPrefill?),
      ),

      GoRoute(
        path: AppRoutes.sellerCapturePhotos,
        name: 'sellerCapturePhotos',
        builder: (context, state) => CapturePartPhotosScreen(
          logo: const AppLogo(width: 110, isDarkBackground: true),
          // The photos already on the listing, to show and change here.
          initialPhotos: (state.extra as List<XFile>?) ?? const [],
          // Hands the photos back to the screen that opened this one.
          onContinue: (photos) async => context.pop(photos),
        ),
      ),
      GoRoute(
        path: AppRoutes.sellerPhotoUpload,
        name: 'sellerPhotoUpload',
        builder: (context, state) => PartPhotoReviewScreen(
          logo: const AppLogo(width: 110, nameColor: Colors.black),
          initialPhotos:
              (state.extra as PhotoReviewRequest?)?.photos ?? const [],
          initialResults: (state.extra as PhotoReviewRequest?)?.results,
        ),
      ),

      // The AI steps of startAiAddPart. The real analysis isn't connected
      // yet: the progress and the answer are samples. Null when going back.
      GoRoute(
        path: AppRoutes.sellerAiAnalysis,
        name: 'sellerAiAnalysis',
        builder: (context, state) => Consumer(
          builder: (context, ref, _) => SimulatedAiAnalysis(
            logo: const AppLogo(width: 114),
            cartCount: ref.watch(cartItemCountProvider),
            onBack: () => context.pop(),
            onNotifications: () => context.push(AppRoutes.notifications),
            onCart: () => context.push(AppRoutes.cart),
            onDone: (found) => context.pop(found),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.sellerAiResults,
        name: 'sellerAiResults',
        // Needs the answer it shows; without one, the flow starts over.
        redirect: (context, state) =>
            state.extra is AiResultsRequest ? null : AppRoutes.sellerDashboard,
        builder: (context, state) {
          final request = state.extra! as AiResultsRequest;
          return Consumer(
            builder: (context, ref, _) => AiResultsScreen(
              logo: const AppLogo(width: 114),
              request: request,
              cartCount: ref.watch(cartItemCountProvider),
              onBack: () => context.pop(),
              onNotifications: () => context.push(AppRoutes.notifications),
              onCart: () => context.push(AppRoutes.cart),
              onEditPhotos: (photos) => editPartPhotos(context, photos),
              onUse: (request) => context.pop(request),
            ),
          );
        },
      ),

      GoRoute(
        path: AppRoutes.sellerOcrResults,
        name: 'sellerOcrResults',
        redirect: (context, state) => switch (state.extra) {
          AiResultsRequest(result: AiIdentification(ocr: _?)) => null,
          _ => AppRoutes.sellerDashboard,
        },
        builder: (context, state) {
          final request = state.extra! as AiResultsRequest;
          return Consumer(
            builder: (context, ref, _) => OcrResultsScreen(
              logo: const AppLogo(width: 114),
              request: request,
              cartCount: ref.watch(cartItemCountProvider),
              onBack: (request) => context.pop(AiResultsBack(request)),
              onNotifications: () => context.push(AppRoutes.notifications),
              onCart: () => context.push(AppRoutes.cart),
              onUse: (request) => context.pop(request),
            ),
          );
        },
      ),

      GoRoute(
        path: AppRoutes.sellerCompatibility,
        name: 'sellerCompatibility',
        redirect: (context, state) => switch (state.extra) {
          AiResultsRequest(compatibility: _?) => null,
          _ => AppRoutes.sellerDashboard,
        },
        builder: (context, state) {
          final request = state.extra! as AiResultsRequest;
          return Consumer(
            builder: (context, ref, _) => VehicleCompatibilityScreen(
              topBar: AiTopBar(
                logo: const AppLogo(width: 114),
                cartCount: ref.watch(cartItemCountProvider),
                onNotifications: () => context.push(AppRoutes.notifications),
                onCart: () => context.push(AppRoutes.cart),
              ),
              request: request,
              onBack: (request) => context.pop(AiResultsBack(request)),
              onDone: (request) => context.pop(request),
            ),
          );
        },
      ),

      GoRoute(
        path: AppRoutes.sellerPriceRecommendation,
        name: 'sellerPriceRecommendation',
        redirect: (context, state) => switch (state.extra) {
          AiResultsRequest(result: AiIdentification(price: _?)) => null,
          _ => AppRoutes.sellerDashboard,
        },
        builder: (context, state) => Consumer(
          builder: (context, ref, _) => PriceRecommendationScreen(
            topBar: AiTopBar(
              logo: const AppLogo(width: 114),
              cartCount: ref.watch(cartItemCountProvider),
              onNotifications: () => context.push(AppRoutes.notifications),
              onCart: () => context.push(AppRoutes.cart),
            ),
            request: state.extra! as AiResultsRequest,
            onBack: () => context.pop(),
            onDone: (request) => context.pop(request),
          ),
        ),
      ),

      GoRoute(
        path: AppRoutes.sellerListingPattern,
        name: 'sellerListing',
        builder: (context, state) =>
            ListingEditorScreen(id: state.pathParameters['id']!),
      ),

      _placeholderRoute(
        path: AppRoutes.sellerPayouts,
        name: 'sellerPayouts',
        title: (l10n) => l10n.sellerPayoutsTitle,
        icon: Icons.payments_rounded,
        showHomeButton: false,
      ),

      // =====================================================
      // Screens opened on top of the tabs (no bottom bar)
      // =====================================================
      // All categories, opened from Home.
      GoRoute(
        path: AppRoutes.categories,
        name: 'categories',
        builder: (context, state) => const CategoriesScreen(),
      ),

      // Parts of one category (the listing isn't built yet).
      GoRoute(
        path: AppRoutes.categoryParts,
        name: 'categoryParts',
        builder: (context, state) {
          final category = PartCategories.byId(
            state.pathParameters['categoryId'] ?? '',
          );
          return AppPlaceholderScreen(
            title: category == null
                ? AppLocalizations.of(context).categoriesTitle
                : category.label(AppLocalizations.of(context)),
            icon: category?.icon ?? Icons.grid_view_rounded,
          );
        },
      ),

      GoRoute(
        path: AppRoutes.vehicleSelection,
        name: 'vehicleSelection',
        builder: (context, state) => const VehicleSelectionScreen(),
      ),

      _placeholderRoute(
        path: AppRoutes.notifications,
        name: 'notifications',
        title: (l10n) => l10n.notifications,
        icon: Icons.notifications_rounded,
      ),

      GoRoute(
        path: AppRoutes.cart,
        name: 'cart',
        builder: (context, state) => const CartScreen(),
      ),

      GoRoute(
        path: AppRoutes.savedParts,
        name: 'savedParts',
        builder: (context, state) => const SavedPartsScreen(),
      ),

      GoRoute(
        path: AppRoutes.checkout,
        name: 'checkout',
        builder: (context, state) => const CheckoutScreen(),
      ),

      _placeholderRoute(
        path: AppRoutes.requestPart,
        name: 'requestPart',
        title: (l10n) => l10n.homeRequestPartTitle,
        icon: Icons.send_rounded,
      ),

      GoRoute(
        path: AppRoutes.partDetails,
        name: 'partDetails',
        builder: (context, state) =>
            PartDetailsScreen(partId: state.pathParameters['partId']!),
      ),

      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),

      GoRoute(
        path: AppRoutes.forgotPassword,
        name: 'forgotPassword',
        // extra: the email typed on the login screen, if any.
        builder: (context, state) => ForgotPasswordScreen(
          initialEmail: state.extra is String ? state.extra! as String : null,
        ),
      ),

      _placeholderRoute(
        path: AppRoutes.register,
        name: 'register',
        title: (l10n) => l10n.placeholderRegisterTitle,
        icon: Icons.person_add_alt_1_rounded,
      ),

      GoRoute(
        path: AppRoutes.workshopRegister,
        name: 'workshopRegister',
        builder: (context, state) => const WorkshopRegisterScreen(),
      ),

      GoRoute(
        path: AppRoutes.sellerRegister,
        name: 'sellerRegister',
        builder: (context, state) => const SellerBusinessDetailsScreen(),
      ),

      GoRoute(
        path: AppRoutes.sellerVerification,
        name: 'sellerVerification',
        builder: (context, state) => const SellerVerificationScreen(),
      ),

      GoRoute(
        path: AppRoutes.sellerStatus,
        name: 'sellerStatus',
        builder: (context, state) => const SellerStatusScreen(),
      ),
    ],

    errorBuilder: (context, state) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),

              const SizedBox(height: 16),

              Text(AppLocalizations.of(context).routeNotFound),

              const SizedBox(height: 16),

              ElevatedButton(
                onPressed: () {
                  context.go(AppRoutes.buyerHome);
                },
                child: Text(AppLocalizations.of(context).routeGoHome),
              ),
            ],
          ),
        ),
      );
    },
  );
}
