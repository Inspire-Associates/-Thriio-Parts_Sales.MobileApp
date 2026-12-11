import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/common/splash/presentation/screens/splash_screen.dart';
import '../../features/common/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/common/welcome/presentation/screens/welcome_screen.dart';
import '../../shared/widgets/feedback/app_placeholder_screen.dart';

import 'app_routes.dart';

GoRouter createAppRouter() {
  return GoRouter(
    initialLocation: AppRoutes.splash,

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

      GoRoute(
        path: AppRoutes.welcome,
        name: 'welcome',
        builder: (context, state) {
          return const WelcomeScreen();
        },
      ),

      GoRoute(
        path: AppRoutes.login,

        name: 'login',

        builder: (context, state) {
          return const AppPlaceholderScreen(
            title: 'Login',

            icon: Icons.login_rounded,
          );
        },
      ),

      GoRoute(
        path: AppRoutes.register,

        name: 'register',

        builder: (context, state) {
          return const AppPlaceholderScreen(
            title: 'Create an Account',

            icon: Icons.person_add_alt_1_rounded,
          );
        },
      ),

      GoRoute(
        path: AppRoutes.buyerHome,

        name: 'buyerHome',

        builder: (context, state) {
          return const AppPlaceholderScreen(
            title: 'Browse Automotive Parts',

            icon: Icons.shopping_bag_outlined,
          );
        },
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

              const Text('Page not found'),

              const SizedBox(height: 16),

              ElevatedButton(
                onPressed: () {
                  context.go(AppRoutes.splash);
                },
                child: const Text('Restart'),
              ),
            ],
          ),
        ),
      );
    },
  );
}
