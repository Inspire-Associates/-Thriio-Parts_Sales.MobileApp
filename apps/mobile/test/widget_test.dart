import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:thriio/app/app.dart';
import 'package:thriio/core/constants/app_constants.dart';
import 'package:thriio/l10n/app_localizations_fr.dart';
import 'package:thriio/features/common/splash/presentation/screens/splash_screen.dart';
import 'package:thriio/features/common/onboarding/presentation/screens/onboarding_screen.dart';

void main() {
  testWidgets('Splash screen displays logo, tagline and loading text', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: ThriioApp()));

    await tester.pump();

    expect(find.byType(SplashScreen), findsOneWidget);

    // French is the default language.
    final fr = AppLocalizationsFr();

    expect(find.text(fr.appTagline), findsOneWidget);

    expect(find.text(fr.appLoading), findsOneWidget);

    // Dispose the splash screen and cancel its timer.
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Splash screen navigates to onboarding', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: ThriioApp()));

    await tester.pump();

    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pump(AppConstants.splashDuration);

    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);

    expect(find.byType(SplashScreen), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
