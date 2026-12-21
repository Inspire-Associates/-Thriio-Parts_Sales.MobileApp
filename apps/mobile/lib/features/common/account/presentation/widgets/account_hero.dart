import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../core/constants/home_assets.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/widgets/localization/language_selector.dart';

/// Top of the Account tab: the marketplace photo from the Home banner,
/// language and notifications on the right, and [child] over the photo.
class AccountHero extends StatelessWidget {
  const AccountHero({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        child: DecoratedBox(
          decoration: const BoxDecoration(color: AppColors.darkNavy),
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  HomeAssets.marketplaceBanner,
                  fit: BoxFit.cover,
                  alignment: Alignment.centerRight,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
              // Keeps the white text readable over the photo.
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.darkNavy.withValues(alpha: 0.96),
                        AppColors.darkNavy.withValues(alpha: 0.82),
                        AppColors.darkNavy.withValues(alpha: 0.25),
                      ],
                      stops: const [0, 0.55, 1],
                    ),
                  ),
                ),
              ),
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 16, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          const LanguageSelector(compact: true),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: () =>
                                context.push(AppRoutes.notifications),
                            tooltip: l10n.notifications,
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.white,
                              foregroundColor: AppColors.primary,
                              fixedSize: const Size(46, 46),
                            ),
                            icon: const Icon(Icons.notifications_none_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      child,
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
