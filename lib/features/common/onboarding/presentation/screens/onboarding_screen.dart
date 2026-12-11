import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../core/constants/app_assets.dart';
import '../../../../../core/storage/onboarding_preferences.dart';
import '../../../../../core/theme/app_colors.dart';

import 'identify_parts_screen.dart';
import 'find_parts_screen.dart';
import 'sell_parts_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _pageController;

  int _currentPage = 0;

  bool _isCompleting = false;
  bool _imagesPrecached = false;

  static const int _totalPages = 3;

  @override
  void initState() {
    super.initState();

    _pageController = PageController(initialPage: 0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_imagesPrecached) {
      _imagesPrecached = true;

      // Preload illustrations to reduce delays
      // when switching between onboarding pages.
      precacheImage(
        const AssetImage(AppAssets.onboardingIdentifyParts),
        context,
        onError: (exception, stackTrace) {},
      );

      precacheImage(
        const AssetImage(AppAssets.onboardingAlternator),
        context,
        onError: (exception, stackTrace) {},
      );

      precacheImage(
        const AssetImage(AppAssets.onboardingSellParts),
        context,
        onError: (exception, stackTrace) {},
      );
    }
  }

  void _nextPage() {
    if (!_pageController.hasClients || _isCompleting) {
      return;
    }

    if (_currentPage < _totalPages - 1) {
      final bool reduceMotion = MediaQuery.of(context).disableAnimations;

      if (reduceMotion) {
        _pageController.jumpToPage(_currentPage + 1);
      } else {
        _pageController.animateToPage(
          _currentPage + 1,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
        );
      }
    } else {
      _completeOnboarding();
    }
  }

  void _skipOnboarding() {
    _completeOnboarding();
  }

  Future<void> _completeOnboarding() async {
    if (_isCompleting || !mounted) {
      return;
    }

    _isCompleting = true;

    // Remember that onboarding was seen so it only shows on first launch.
    await OnboardingPreferences.instance.markCompleted();

    if (!mounted) return;

    // Open the marketplace directly. Login is only asked for
    // when the user needs it (checkout, orders, selling).
    context.go(AppRoutes.buyerHome);
  }

  void _onPageChanged(int index) {
    if (!mounted) return;

    setState(() {
      _currentPage = index;
    });
  }

  @override
  void dispose() {
    _pageController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: AppColors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.white,

        body: PageView(
          controller: _pageController,

          onPageChanged: _onPageChanged,

          physics: const PageScrollPhysics(),

          children: [
            // Onboarding Screen 01
            IdentifyPartsScreen(onNext: _nextPage, onSkip: _skipOnboarding),

            // Onboarding Screen 02
            FindPartsScreen(onNext: _nextPage, onSkip: _skipOnboarding),

            // Onboarding Screen 03
            SellPartsScreen(onGetStarted: _completeOnboarding),
          ],
        ),
      ),
    );
  }
}
