import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/widgets/buttons/app_primary_button.dart';

/// Opens the guest profile popup just below [anchor] (the profile icon),
/// aligned to its right edge.
///
/// Step 1 offers Log In / Create Account; Create Account moves to step 2,
/// where the user picks a workshop or seller account.
Future<void> showHomeProfileMenu(BuildContext context, Rect anchor) {
  final l10n = AppLocalizations.of(context);

  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: 0.12),
    transitionDuration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 160),
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      final screenWidth = MediaQuery.sizeOf(dialogContext).width;
      final menuWidth = math.min(320.0, screenWidth - AppSpacing.md * 2);
      final right = math.max(AppSpacing.md, screenWidth - anchor.right);

      return Stack(
        children: [
          Positioned(
            top: anchor.bottom + AppSpacing.sm,
            right: right,
            width: menuWidth,
            child: Semantics(
              scopesRoute: true,
              namesRoute: true,
              explicitChildNodes: true,
              label: l10n.profile,
              child: _ProfileMenuCard(l10n: l10n),
            ),
          ),
        ],
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );

      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          alignment: Alignment.topRight,
          scale: Tween<double>(begin: 0.94, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Two steps inside one popup card:
///  1. Log In / Create Account.
///  2. After "Create Account": choose workshop or seller account.
class _ProfileMenuCard extends StatefulWidget {
  const _ProfileMenuCard({required this.l10n});

  final AppLocalizations l10n;

  @override
  State<_ProfileMenuCard> createState() => _ProfileMenuCardState();
}

class _ProfileMenuCardState extends State<_ProfileMenuCard> {
  bool _showAccountTypes = false;

  AppLocalizations get l10n => widget.l10n;

  /// Closes the popup, then opens [route].
  void _openRoute(String route) {
    final router = GoRouter.of(context);

    Navigator.of(context).pop();

    router.push(route);
  }

  void _setStep({required bool accountTypes}) {
    setState(() => _showAccountTypes = accountTypes);
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.75;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 200);

    // Android back on step 2 returns to step 1 instead of closing.
    return PopScope(
      canPop: !_showAccountTypes,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _setStep(accountTypes: false);
      },
      child: Material(
        color: AppColors.surface,
        elevation: 6,
        shadowColor: AppColors.primary.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: AnimatedSize(
              duration: duration,
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: AnimatedSwitcher(
                duration: duration,
                layoutBuilder: (current, previous) =>
                    current ?? const SizedBox.shrink(),
                transitionBuilder: (child, animation) {
                  final fromRight = child.key == const ValueKey('types');
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: Offset(fromRight ? 0.08 : -0.08, 0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: _showAccountTypes
                    ? _buildAccountTypesStep()
                    : _buildSignInStep(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // =========================
  // Step 1: Log In / Create Account
  // =========================
  Widget _buildSignInStep() {
    return Column(
      key: const ValueKey('signIn'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepHeader(
          leading: Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.lavender,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_rounded,
              color: AppColors.darkPurple,
            ),
          ),
          title: l10n.drawerLoginTitle,
          subtitle: l10n.drawerLoginSubtitle,
        ),

        const SizedBox(height: AppSpacing.md),

        AppPrimaryButton(
          text: l10n.login,
          icon: Icons.login_rounded,
          width: double.infinity,
          height: 46,
          onPressed: () => _openRoute(AppRoutes.login),
        ),

        const SizedBox(height: AppSpacing.sm),

        SizedBox(
          height: 46,
          child: OutlinedButton.icon(
            onPressed: () => _setStep(accountTypes: true),
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.arrow_forward_rounded, size: 20),
            label: Text(l10n.createAccount),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.secondary, width: 1.4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              textStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // =========================
  // Step 2: choose account type
  // =========================
  Widget _buildAccountTypesStep() {
    return Column(
      key: const ValueKey('types'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepHeader(
          leading: IconButton(
            onPressed: () => _setStep(accountTypes: false),
            tooltip: l10n.back,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.background,
              fixedSize: const Size(44, 44),
            ),
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.primary,
            ),
          ),
          title: l10n.accountTypeTitle,
          subtitle: l10n.accountTypeSubtitle,
        ),

        const SizedBox(height: AppSpacing.sm + 4),

        _ProfileMenuLink(
          icon: Icons.home_repair_service_outlined,
          iconColor: AppColors.darkTeal,
          title: l10n.drawerRegisterWorkshop,
          subtitle: l10n.drawerRegisterWorkshopSubtitle,
          onTap: () => _openRoute(AppRoutes.workshopRegister),
        ),

        const SizedBox(height: AppSpacing.sm),

        _ProfileMenuLink(
          icon: Icons.storefront_outlined,
          iconColor: AppColors.darkPurple,
          title: l10n.drawerBecomeSeller,
          subtitle: l10n.drawerBecomeSellerSubtitle,
          onTap: () => _openRoute(AppRoutes.sellerRegister),
        ),
      ],
    );
  }
}

class _StepHeader extends StatelessWidget {
  const _StepHeader({
    required this.leading,
    required this.title,
    required this.subtitle,
  });

  final Widget leading;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        leading,
        const SizedBox(width: AppSpacing.sm + 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileMenuLink extends StatelessWidget {
  const _ProfileMenuLink({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm + 2),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: AppSpacing.sm + 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
