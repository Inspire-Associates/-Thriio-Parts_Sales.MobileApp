import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/network/api_client.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../auth/domain/entities/auth_user.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../application/account_controller.dart';

/// [UserAvatar] with the picture that stands for the signed-in user (see
/// [profilePictureUrlProvider]); follows uploads and removals right away.
class ProfileAvatar extends ConsumerWidget {
  const ProfileAvatar({
    super.key,
    required this.user,
    this.size = 44,
    this.color = AppColors.darkPurple,
  });

  final AuthUser user;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = ref.watch(profilePictureUrlProvider);

    return UserAvatar(
      user: AuthUser(
        email: user.email,
        fullName: user.fullName,
        role: user.role,
        avatarUrl: url,
      ),
      size: size,
      color: color,
    );
  }
}

/// Round avatar: the user's photo, or their initial.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.user,
    this.size = 44,
    this.color = AppColors.darkPurple,
  });

  final AuthUser user;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final url = user.avatarUrl;
    if (url == null) return _initial();

    return ClipOval(
      child: Image.network(
        resolveMediaUrl(url),
        width: size,
        height: size,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => _initial(),
      ),
    );
  }

  Widget _initial() {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: ExcludeSemantics(
        child: Text(
          user.initial,
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            color: Colors.white,
            fontSize: size * 0.46,
            height: 1,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;

    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.logout_rounded, size: 20),
      label: Text(AppLocalizations.of(context).logout),
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        backgroundColor: color.withValues(alpha: 0.05),
        minimumSize: const Size.fromHeight(52),
        textStyle: AppTypography.button,
        side: BorderSide(color: color, width: 1.2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
    );
  }
}

enum _LogoutChoice { cancel, addPassword, logout }

/// Asks for confirmation, then signs the user out.
///
/// An account without a password ([onAddPassword] given) is warned that it
/// will need an email code to come back, and offered to add one first.
Future<void> confirmLogout(
  BuildContext context,
  AuthRepository repository, {
  VoidCallback? onAddPassword,
}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);

  final choice = await showDialog<_LogoutChoice>(
    context: context,
    builder: (dialogContext) {
      void close(_LogoutChoice choice) =>
          Navigator.of(dialogContext).pop(choice);

      return AlertDialog(
        title: Text(l10n.logoutConfirmTitle),
        content: Text(
          onAddPassword == null
              ? l10n.logoutConfirmBody
              : l10n.logoutNoPasswordBody,
        ),
        actions: [
          TextButton(
            onPressed: () => close(_LogoutChoice.cancel),
            child: Text(l10n.logoutCancel),
          ),
          if (onAddPassword != null)
            FilledButton.icon(
              onPressed: () => close(_LogoutChoice.addPassword),
              icon: const Icon(Icons.key_rounded, size: 18),
              label: Text(l10n.passwordAddAction),
            ),
          TextButton(
            onPressed: () => close(_LogoutChoice.logout),
            child: Text(l10n.logout),
          ),
        ],
      );
    },
  );

  if (choice == _LogoutChoice.addPassword) {
    onAddPassword?.call();
    return;
  }
  if (choice != _LogoutChoice.logout) return;

  await repository.logout();

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(l10n.logoutSuccess),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary,
      ),
    );
}
