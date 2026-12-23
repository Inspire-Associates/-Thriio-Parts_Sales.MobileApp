import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../auth/domain/entities/auth_user.dart';
import '../screens/details/account_detail_scaffold.dart';
import '../screens/details/edit_profile_screen.dart';
import '../screens/details/manage_profile_screen.dart';
import 'account_widgets.dart';
import 'password_section.dart';

/// Navy card with who is signed in: avatar, name, email, account type and
/// the way into their profile.
class AccountProfileCard extends StatelessWidget {
  const AccountProfileCard({super.key, required this.user});

  final AuthUser user;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    // A workshop has business pages too, so it gets a menu of them.
    final isWorkshop = user.role != 'CUSTOMER' && user.role != 'SELLER';

    final type = switch (user.role) {
      'CUSTOMER' => l10n.accountTypePersonal,
      'SELLER' => l10n.accountTypeSeller,
      _ => l10n.accountTypeWorkshop,
    };

    return DecoratedBox(
      // Continues the navy of the top bar, then curves into the page.
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(26)),
        child: CustomPaint(
          painter: const _BrandWavePainter(),
          child: Stack(
            children: [
              Positioned(
                right: 20,
                bottom: 22,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: 0.9,
                    // Fades out the floor shadow under the wheels.
                    child: ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: (bounds) => const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black,
                          Colors.black,
                          Colors.transparent,
                        ],
                        stops: [0, 0.86, 1],
                      ).createShader(bounds),
                      child: Image.asset(
                        'assets/images/account/profile_car.png',
                        width: 136,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 2, 10, 14),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(18, 20, 14, 18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: AppColors.white.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ProfileAvatar(
                            user: user,
                            size: 72,
                            color: AppColors.secondary,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Semantics(
                                  header: true,
                                  child: Text(
                                    user.displayName,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.pageHeading.copyWith(
                                      fontSize: 22,
                                      color: AppColors.white,
                                    ),
                                  ),
                                ),
                                if (user.displayName != user.email) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    user.email,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.supporting.copyWith(
                                      color: AppColors.white.withValues(
                                        alpha: 0.86,
                                      ),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 9),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    _typeChip(type),
                                    // Code-only accounts: a nudge to add one.
                                    const AddPasswordTag(),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      OutlinedButton.icon(
                        onPressed: () => openAccountPage(
                          context,
                          isWorkshop
                              ? const ManageProfileScreen()
                              : const EditProfileScreen(showPhoto: true),
                        ),
                        icon: Icon(
                          isWorkshop
                              ? Icons.manage_accounts_outlined
                              : Icons.edit_outlined,
                          size: 20,
                        ),
                        label: Text(
                          isWorkshop
                              ? l10n.accountManageProfile
                              : l10n.accountEditProfile,
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.white,
                          minimumSize: const Size(0, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          side: BorderSide(
                            color: AppColors.white.withValues(alpha: 0.8),
                            width: 1.3,
                          ),
                          shape: const StadiumBorder(),
                          textStyle: AppTypography.button.copyWith(
                            fontSize: 15,
                          ),
                        ),
                      ),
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

  Widget _typeChip(String type) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.darkTeal,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.accent),
      ),
      child: Text(
        type,
        style: AppTypography.navigation.copyWith(
          fontSize: 12,
          color: AppColors.white,
        ),
      ),
    );
  }
}

/// Two soft teal and purple waves in the bottom-right corner.
class _BrandWavePainter extends CustomPainter {
  const _BrandWavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    void wave(double start, double rise, List<Color> colors) {
      final path = Path()
        ..moveTo(w * start, h)
        ..cubicTo(w * (start + 0.25), h, w * 0.78, h - rise * 0.35, w, h - rise)
        ..lineTo(w, h)
        ..close();

      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(colors: colors)
              .createShader(Rect.fromLTWH(w * start, h - rise, w, rise)),
      );
    }

    wave(0.18, h * 0.36, [
      AppColors.secondary.withValues(alpha: 0),
      AppColors.secondary.withValues(alpha: 0.28),
    ]);
    wave(0.3, h * 0.25, [
      AppColors.accent.withValues(alpha: 0.12),
      AppColors.accent.withValues(alpha: 0.75),
    ]);
  }

  @override
  bool shouldRepaint(_BrandWavePainter oldDelegate) => false;
}
