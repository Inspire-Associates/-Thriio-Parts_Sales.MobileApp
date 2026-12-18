import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/widgets/buttons/app_primary_button.dart';

/// Bottom sheet behind "Sign in / Register": Log In, or pick the kind of
/// account to create.
Future<void> showAuthOptionsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    builder: (sheetContext) {
      final l10n = AppLocalizations.of(sheetContext);

      void open(String route) {
        final router = GoRouter.of(context);
        Navigator.of(sheetContext).pop();
        router.push(route);
      }

      Widget option(
        IconData icon,
        String title,
        String subtitle,
        String route,
      ) {
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: ListTile(
            onTap: () => open(route),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppColors.border),
            ),
            leading: Icon(icon, color: AppColors.darkTeal),
            title: Text(
              title,
              style: AppTypography.navigation.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              subtitle,
              style: AppTypography.supporting.copyWith(fontSize: 12),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
          ),
        );
      }

      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.drawerLoginTitle,
                  textAlign: TextAlign.center,
                  style: AppTypography.sectionHeading,
                ),
              ),
              const SizedBox(height: 18),
              AppPrimaryButton(
                text: l10n.login,
                icon: Icons.login_rounded,
                width: double.infinity,
                height: 50,
                onPressed: () => open(AppRoutes.login),
              ),
              const SizedBox(height: 22),
              Text(
                l10n.accountNewToThriio,
                textAlign: TextAlign.center,
                style: AppTypography.supporting,
              ),
              option(
                Icons.home_repair_service_outlined,
                l10n.drawerRegisterWorkshop,
                l10n.drawerRegisterWorkshopSubtitle,
                AppRoutes.workshopRegister,
              ),
              option(
                Icons.storefront_outlined,
                l10n.drawerBecomeSeller,
                l10n.drawerBecomeSellerSubtitle,
                AppRoutes.sellerRegister,
              ),
            ],
          ),
        ),
      );
    },
  );
}
