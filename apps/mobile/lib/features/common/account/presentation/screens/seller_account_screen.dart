import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../auth/domain/entities/auth_user.dart';
import '../widgets/account_profile_card.dart';
import '../widgets/account_section.dart';
import '../widgets/logout_button.dart';
import 'signed_in_account_page.dart';
import 'details/account_detail_scaffold.dart';
import 'details/notification_preferences_screen.dart';
import 'details/support_screens.dart';
import '../widgets/password_section.dart';

/// Minimal for now: verification, settings and support.
class SellerAccountScreen extends StatelessWidget {
  const SellerAccountScreen({super.key, required this.user});

  final AuthUser user;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SignedInAccountPage(
      profile: AccountProfileCard(user: user),
      children: [
        AccountSection.menu(
          title: l10n.sellerAccountVerification,
          items: [
            AccountItem(
              Icons.verified_user_outlined,
              l10n.sellerAccountVerification,
              // The verification screen moves on to the status screen by
              // itself once the application has been sent.
              () => context.push(AppRoutes.sellerVerification),
            ),
          ],
        ),
        const PasswordSection(),
        AccountSection.menu(
          title: l10n.accountSettingsSupport,
          items: [
            AccountItem(
              Icons.notifications_none_rounded,
              l10n.accountNotificationPrefs,
              () => openAccountPage(
                context,
                const NotificationPreferencesScreen(),
              ),
            ),
            AccountItem(
              Icons.lock_outline_rounded,
              l10n.accountPrivacySecurity,
              () => openAccountPage(context, PrivacySecurityScreen(user: user)),
            ),
            AccountItem(
              Icons.support_agent_outlined,
              l10n.accountHelp,
              () => openAccountPage(context, const HelpScreen()),
            ),
          ],
        ),
        const AccountLogoutSection(),
      ],
    );
  }
}
