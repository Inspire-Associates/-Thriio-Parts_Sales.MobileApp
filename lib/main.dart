import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/localization/app_language_controller.dart';
import 'core/storage/onboarding_preferences.dart';

Future<void> main() async {
  // Initialize Flutter bindings
  WidgetsFlutterBinding.ensureInitialized();

  // Restore the previously selected language and
  // whether onboarding has already been completed
  await Future.wait([
    AppLanguageController.instance.initialize(),
    OnboardingPreferences.instance.initialize(),
  ]);

  // Launch the application with Riverpod
  runApp(const ProviderScope(child: ThriioApp()));
}
