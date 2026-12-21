import 'package:shared_preferences/shared_preferences.dart';

/// Remembers whether the user has already seen the onboarding screens,
/// so onboarding is only shown on the first launch.
class OnboardingPreferences {
  OnboardingPreferences._();

  static final OnboardingPreferences instance = OnboardingPreferences._();

  static const String _onboardingCompletedKey = 'thriio_onboarding_completed';

  bool _isCompleted = false;

  /// True once the user has finished or skipped onboarding.
  bool get isCompleted => _isCompleted;

  /// Reads the saved value. Call once in main() before runApp().
  Future<void> initialize() async {
    try {
      final preferences = await SharedPreferences.getInstance();

      _isCompleted = preferences.getBool(_onboardingCompletedKey) ?? false;
    } catch (error) {
      // If storage cannot be read, show onboarding again.
      _isCompleted = false;
    }
  }

  /// Saves that onboarding has been completed.
  Future<void> markCompleted() async {
    _isCompleted = true;

    try {
      final preferences = await SharedPreferences.getInstance();

      await preferences.setBool(_onboardingCompletedKey, true);
    } catch (error) {
      // Onboarding stays completed for the current session even if
      // the value could not be saved.
    }
  }
}
