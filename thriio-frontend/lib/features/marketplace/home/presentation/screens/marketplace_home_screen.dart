import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../l10n/app_localizations.dart';

import '../../../../../shared/models/part_summary.dart';
import '../../../../../shared/widgets/cards/product_card.dart';

import '../../../../buyer/cart/application/cart_controller.dart';
import '../../../../common/auth/presentation/providers/current_user_provider.dart';

import '../../data/home_sample_data.dart';

import '../widgets/home_action_cards.dart';
import '../widgets/home_category_grid.dart';
import '../widgets/home_header.dart';
import '../widgets/home_promo_banner.dart';
import '../widgets/home_search_bar.dart';
import '../widgets/home_section_header.dart';

class MarketplaceHomeScreen extends ConsumerStatefulWidget {
  const MarketplaceHomeScreen({super.key});

  @override
  ConsumerState<MarketplaceHomeScreen> createState() =>
      _MarketplaceHomeScreenState();
}

class _MarketplaceHomeScreenState extends ConsumerState<MarketplaceHomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final Set<String> _favouritePartIds = {};

  static const double _maxContentWidth = 720;

  // ==========================================
  // Favourite Management
  // ==========================================

  void _toggleFavourite(PartSummary part) {
    setState(() {
      if (!_favouritePartIds.remove(part.id)) {
        _favouritePartIds.add(part.id);
      }
    });
  }

  // ==========================================
  // Shopping Cart
  // ==========================================

  void _addToCart(PartSummary part) {
    ref.read(cartProvider.notifier).add(part.id);

    final l10n = AppLocalizations.of(context);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.partAddedToCart(part.name)),

          behavior: SnackBarBehavior.floating,

          backgroundColor: AppColors.primary,

          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,

        statusBarIconBrightness: Brightness.dark,

        statusBarBrightness: Brightness.light,

        systemNavigationBarColor: Colors.transparent,

        systemNavigationBarIconBrightness: Brightness.dark,
      ),

      child: Scaffold(
        key: _scaffoldKey,

        backgroundColor: AppColors.background,

        body: SafeArea(
          bottom: false,

          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxContentWidth),

              child: Column(
                children: [
                  // =================================
                  // Fixed Header
                  // =================================

                  HomeHeader(
                    hasUnreadNotifications: false,

                    // Only signed-in buyers have a cart.
                    showCart: ref.watch(
                      currentUserProvider.select(
                        (user) =>
                            user?.role == 'CUSTOMER' ||
                            user?.role == 'WORKSHOP',
                      ),
                    ),

                    cartItemCount: ref.watch(cartItemCountProvider),

                    onCartPressed: () {
                      context.push(AppRoutes.cart);
                    },

                    onNotificationsPressed: () {
                      context.push(AppRoutes.notifications);
                    },
                  ),

                  // =================================
                  // Scrollable Marketplace Content
                  // =================================
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),

                      children: [
                        // Promotional Banner

                        const HomePromoBanner(),

                        const SizedBox(height: 10),

                        // Search Bar
                        HomeSearchBar(
                          onTap: () {
                            context.go(AppRoutes.buyerSearch);
                          },

                          onCameraTap: () {
                            context.go(AppRoutes.buyerSearch);
                          },
                        ),

                        const SizedBox(height: 12),

                        // Vehicle Selection
                        SelectVehicleCard(
                          onTap: () {
                            context.push(AppRoutes.vehicleSelection);
                          },
                        ),

                        const SizedBox(height: 10),

                        // Shop by Category
                        HomeSectionHeader(
                          title: l10n.homeShopByCategory,

                          icon: Icons.grid_view_rounded,

                          iconColor: AppColors.accent,

                          onViewAll: () {
                            context.push(AppRoutes.categories);
                          },
                        ),

                        const SizedBox(height: 5),

                        HomeCategoryGrid(
                          categories: HomeSampleData.categories,

                          onCategoryTap: (category) {
                            context.push(AppRoutes.categories);
                          },
                        ),

                        const SizedBox(height: 10),

                        // Featured Products
                        HomeSectionHeader(
                          title: l10n.homeFeaturedParts,

                          icon: Icons.star_rounded,

                          iconColor: AppColors.accent,

                          onViewAll: () {
                            context.go(AppRoutes.buyerSearch);
                          },
                        ),

                        const SizedBox(height: 5),

                        _FeaturedPartsRow(
                          parts: HomeSampleData.featuredParts,

                          favouriteIds: _favouritePartIds,

                          onPartTap: (part) {
                            context.push(AppRoutes.partDetailsFor(part.id));
                          },

                          onAddToCart: _addToCart,

                          onFavouriteToggle: _toggleFavourite,
                        ),

                        const SizedBox(height: 16),

                        // Request a Part
                        RequestPartCard(
                          onCreateRequest: () {
                            context.push(AppRoutes.requestPart);
                          },
                        ),

                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// Featured Products Horizontal List
// ==========================================

class _FeaturedPartsRow extends StatelessWidget {
  const _FeaturedPartsRow({
    required this.parts,
    required this.favouriteIds,
    required this.onPartTap,
    required this.onAddToCart,
    required this.onFavouriteToggle,
  });

  final List<PartSummary> parts;

  final Set<String> favouriteIds;

  final ValueChanged<PartSummary> onPartTap;

  final ValueChanged<PartSummary> onAddToCart;

  final ValueChanged<PartSummary> onFavouriteToggle;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);

        final double cardWidth;

        if (constraints.maxWidth < 300 || textScale > 1.4) {
          cardWidth = constraints.maxWidth * 0.85;
        } else {
          cardWidth = (constraints.maxWidth - 10) / 2;
        }

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,

          clipBehavior: Clip.none,

          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                for (int index = 0; index < parts.length; index++) ...[
                  if (index > 0) const SizedBox(width: 10),

                  SizedBox(
                    width: cardWidth,

                    child: ProductCard(
                      horizontal: cardWidth >= 260,
                      part: parts[index],

                      isFavourite: favouriteIds.contains(parts[index].id),

                      onTap: () {
                        onPartTap(parts[index]);
                      },

                      onAddToCart: () {
                        onAddToCart(parts[index]);
                      },

                      onFavouriteToggle: () {
                        onFavouriteToggle(parts[index]);
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
