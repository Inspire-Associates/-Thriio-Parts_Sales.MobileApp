import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../../core/constants/app_assets.dart';
import '../../../../../core/constants/home_assets.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../l10n/app_localizations.dart';

class HomePromoBanner extends StatefulWidget {
  const HomePromoBanner({super.key});

  @override
  State<HomePromoBanner> createState() => _HomePromoBannerState();
}

class _HomePromoBannerState extends State<HomePromoBanner> {
  static const int _slideCount = 3;

  final PageController _pageController = PageController();

  Timer? _timer;

  int _currentIndex = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    _timer?.cancel();

    final reduceMotion = MediaQuery.of(context).disableAnimations;

    if (!reduceMotion) {
      _timer = Timer.periodic(const Duration(seconds: 5), (_) => _nextSlide());
    }
  }

  void _nextSlide() {
    if (!mounted || !_pageController.hasClients) {
      return;
    }

    // Pause auto-play while the Home tab is hidden behind another tab.
    if (!TickerMode.valuesOf(context).enabled) {
      return;
    }

    final nextIndex = (_currentIndex + 1) % _slideCount;

    _pageController.animateToPage(
      nextIndex,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        final height = (width * 0.37).clamp(154.0, 250.0).toDouble();

        return Column(
          children: [
            SizedBox(
              height: height,

              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),

                child: PageView(
                  controller: _pageController,

                  onPageChanged: (index) {
                    setState(() {
                      _currentIndex = index;
                    });
                  },

                  children: [
                    _BannerSlide(
                      semanticsLabel: l10n.homeBannerSlideLabel(1, 3),

                      imageAsset: HomeAssets.marketplaceBanner,

                      content: const _BrandContent(),
                    ),

                    _BannerSlide(
                      semanticsLabel: l10n.homeBannerSlideLabel(2, 3),

                      imageAsset: HomeAssets.marketplaceBanner,

                      content: _BannerText(
                        title: l10n.homeBannerFitTitle,
                        subtitle: l10n.homeBannerFitSubtitle,
                      ),
                    ),

                    _BannerSlide(
                      semanticsLabel: l10n.homeBannerSlideLabel(3, 3),

                      imageAsset: AppAssets.onboardingIdentifyParts,

                      // Portrait illustration: show it whole, not cropped.
                      imageFit: BoxFit.contain,

                      content: _BannerText(
                        title: l10n.homeBannerSellTitle,
                        subtitle: l10n.homeBannerSellSubtitle,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 9),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,

              children: List.generate(_slideCount, (index) {
                return GestureDetector(
                  onTap: () {
                    _pageController.animateToPage(
                      index,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },

                  child: Padding(
                    padding: const EdgeInsets.all(3),

                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),

                      width: 7,
                      height: 7,

                      decoration: BoxDecoration(
                        shape: BoxShape.circle,

                        color: index == _currentIndex
                            ? AppColors.accent
                            : AppColors.secondary.withValues(alpha: 0.25),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        );
      },
    );
  }
}

class _BannerSlide extends StatelessWidget {
  const _BannerSlide({
    required this.imageAsset,
    required this.content,
    required this.semanticsLabel,
    this.imageFit = BoxFit.cover,
  });

  final String imageAsset;
  final Widget content;
  final String semanticsLabel;

  /// Wide banner photos fill the full height (cover), so no hard photo
  /// edges show above or below them.
  final BoxFit imageFit;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: semanticsLabel,

      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,

            colors: [AppColors.darkNavy, AppColors.primary],
          ),
        ),

        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              fit: StackFit.expand,

              children: [
                Positioned(
                  top: 0,
                  bottom: 0,
                  right: 0,

                  width: constraints.maxWidth * 0.62,

                  // Fade the photo's left edge into the navy background
                  // so no hard vertical line is visible.
                  child: ShaderMask(
                    blendMode: BlendMode.dstIn,

                    shaderCallback: (bounds) {
                      return const LinearGradient(
                        colors: [Colors.transparent, Colors.black],
                        stops: [0, 0.4],
                      ).createShader(bounds);
                    },

                    child: Image.asset(
                      imageAsset,
                      fit: imageFit,
                      alignment: Alignment.centerRight,
                      excludeFromSemantics: true,

                      errorBuilder: (_, error, stackTrace) {
                        return const Center(
                          child: Icon(
                            Icons.directions_car_rounded,
                            color: AppColors.accent,
                            size: 65,
                          ),
                        );
                      },
                    ),
                  ),
                ),

                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.darkNavy,
                          AppColors.darkNavy.withValues(alpha: 0.95),
                          Colors.transparent,
                        ],

                        stops: const [0, 0.37, 0.65],
                      ),
                    ),
                  ),
                ),

                Align(
                  alignment: Alignment.centerLeft,

                  child: SizedBox(
                    width: constraints.maxWidth * 0.57,

                    child: Padding(
                      padding: const EdgeInsets.all(12),

                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: content,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BrandContent extends StatelessWidget {
  const _BrandContent();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    const headlineStyle = TextStyle(
      fontFamily: 'Manrope',
      color: AppColors.white,
      fontSize: 27,
      fontWeight: FontWeight.w800,
      height: 1.05,
      letterSpacing: -0.5,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(l10n.homeBannerTaglineLine1, style: headlineStyle),

        Text(l10n.homeBannerTaglineLine2, style: headlineStyle),

        Text(
          l10n.homeBannerTaglineLine3,
          style: headlineStyle.copyWith(color: AppColors.accent),
        ),

        const SizedBox(height: 15),

        Row(
          children: [
            _TrustBadge(
              icon: Icons.verified_user_outlined,
              label: l10n.homeBannerVerifiedSellers,
            ),

            const _TrustDivider(),

            _TrustBadge(
              icon: Icons.local_shipping_outlined,
              label: l10n.homeBannerFastDelivery,
            ),

            const _TrustDivider(),

            _TrustBadge(
              icon: Icons.workspace_premium_outlined,
              label: l10n.homeBannerQualityParts,
            ),
          ],
        ),
      ],
    );
  }
}

class _BannerText extends StatelessWidget {
  const _BannerText({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 210,

      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Manrope',
              color: AppColors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            subtitle,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrustBadge extends StatelessWidget {
  const _TrustBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final words = label.split(' ');

    final displayLabel = words.length > 1
        ? '${words.first}\n${words.skip(1).join(' ')}'
        : label;

    return Row(
      children: [
        Icon(icon, color: AppColors.accent, size: 23),

        const SizedBox(width: 5),

        Text(
          displayLabel,
          style: const TextStyle(
            color: AppColors.white,
            fontSize: 11,
            fontWeight: FontWeight.w500,
            height: 1.1,
          ),
        ),
      ],
    );
  }
}

class _TrustDivider extends StatelessWidget {
  const _TrustDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 25,
      margin: const EdgeInsets.symmetric(horizontal: 7),

      color: AppColors.white.withValues(alpha: 0.3),
    );
  }
}
