import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../auth/domain/entities/auth_user.dart';
import '../widgets/account_profile_card.dart';
import '../widgets/account_section.dart';
import '../widgets/logout_button.dart';
import 'signed_in_account_page.dart';
import 'details/account_detail_scaffold.dart';
import 'details/account_empty_screen.dart';
import 'details/account_orders_screen.dart';
import 'details/notification_preferences_screen.dart';
import 'details/support_screens.dart';

class WorkshopAccountScreen extends StatelessWidget {
  const WorkshopAccountScreen({super.key, required this.user});

  final AuthUser user;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    void orders() => openAccountPage(
      context,
      AccountOrdersScreen(title: l10n.accountWorkshopOrders),
    );

    return SignedInAccountPage(
      profile: AccountProfileCard(user: user),
      children: [
        AccountSection.shortcuts(
          title: l10n.accountWorkshopOrders,
          onViewAll: orders,
          tint: AppColors.lavender,
          iconColor: AppColors.primary,
          items: [
            AccountItem(
              Icons.credit_card_outlined,
              l10n.accountToPay,
              () => openAccountPage(
                context,
                AccountOrdersScreen(
                  title: l10n.accountWorkshopOrders,
                  initialIndex: 1,
                ),
              ),
            ),
            AccountItem(
              Icons.inventory_2_outlined,
              l10n.accountToShip,
              () => openAccountPage(
                context,
                AccountOrdersScreen(
                  title: l10n.accountWorkshopOrders,
                  initialIndex: 2,
                ),
              ),
            ),
            AccountItem(
              Icons.local_shipping_outlined,
              l10n.accountShipped,
              () => openAccountPage(
                context,
                AccountOrdersScreen(
                  title: l10n.accountWorkshopOrders,
                  initialIndex: 3,
                ),
              ),
            ),
            AccountItem(
              Icons.rate_review_outlined,
              l10n.accountToReview,
              () => openAccountPage(
                context,
                AccountOrdersScreen(
                  title: l10n.accountWorkshopOrders,
                  initialIndex: 4,
                ),
              ),
            ),
            AccountItem(
              Icons.assignment_return_outlined,
              l10n.accountReturns,
              () => openAccountPage(
                context,
                AccountOrdersScreen(
                  title: l10n.accountWorkshopOrders,
                  initialIndex: 5,
                ),
              ),
            ),
          ],
        ),
        AccountSection.shortcuts(
          title: l10n.accountPurchasing,
          items: [
            AccountItem(
              Icons.receipt_long_outlined,
              l10n.accountInvoices,
              () => openAccountPage(
                context,
                AccountEmptyScreen(
                  title: l10n.accountInvoices,
                  icon: Icons.receipt_long_outlined,
                  message: l10n.accountEmptyInvoices,
                ),
              ),
            ),
            AccountItem(
              Icons.replay_rounded,
              l10n.accountQuickReorder,
              () => openAccountPage(
                context,
                AccountEmptyScreen(
                  title: l10n.accountQuickReorder,
                  icon: Icons.replay_rounded,
                  message: l10n.accountEmptyQuickReorder,
                ),
              ),
            ),
            AccountItem(
              Icons.directions_car_outlined,
              l10n.accountSavedVehicles,
              () => openAccountPage(
                context,
                AccountEmptyScreen(
                  title: l10n.accountSavedVehicles,
                  icon: Icons.directions_car_outlined,
                  message: l10n.accountEmptyVehicles,
                ),
              ),
            ),
            AccountItem(
              Icons.favorite_border_rounded,
              l10n.accountSavedParts,
              () => openAccountPage(
                context,
                AccountEmptyScreen(
                  title: l10n.accountSavedParts,
                  icon: Icons.favorite_border_rounded,
                  message: l10n.accountEmptySavedParts,
                ),
              ),
            ),
          ],
        ),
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
