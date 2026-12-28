import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../core/localization/app_language_controller.dart';
import '../features/common/account/presentation/widgets/profile_change_notice.dart';
import '../features/common/auth/presentation/providers/auth_repository_provider.dart';
import '../l10n/app_localizations.dart';

import 'router/app_router.dart';

class ThriioApp extends ConsumerStatefulWidget {
  const ThriioApp({super.key});

  @override
  ConsumerState<ThriioApp> createState() => _ThriioAppState();
}

class _ThriioAppState extends ConsumerState<ThriioApp> {
  late final GoRouter _router;

  final AppLanguageController _languageController =
      AppLanguageController.instance;

  @override
  void initState() {
    super.initState();

    // Initialize the application router
    _router = createAppRouter(
      currentUser: ref.read(authRepositoryProvider).currentUser,
    );
  }

  @override
  void dispose() {
    // Dispose the router to prevent memory leaks
    _router.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _languageController,

      builder: (context, child) {
        return MaterialApp.router(
          // Application name
          title: AppConstants.appName,

          // Remove debug banner
          debugShowCheckedModeBanner: false,

          // Application theme
          theme: AppTheme.light,

          themeMode: ThemeMode.light,

          // Selected application language
          locale: _languageController.locale,

          // Supported application languages
          supportedLocales: AppLocalizations.supportedLocales,

          // Application localization delegates
          localizationsDelegates: AppLocalizations.localizationsDelegates,

          // Application navigation
          routerConfig: _router,

          // Tells sellers when their name or phone change is decided
          builder: (context, child) =>
              ProfileChangeNotice(router: _router, child: child!),
        );
      },
    );
  }
}
