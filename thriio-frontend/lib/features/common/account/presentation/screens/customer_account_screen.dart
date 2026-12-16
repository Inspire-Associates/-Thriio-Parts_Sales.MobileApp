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
import 'details/edit_profile_screen.dart';

class CustomerAccountScreen extends StatelessWidget {
  const CustomerAccountScreen({super.key, required this.user});

  final AuthUser user;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    void orders() => openAccountPage(
      context,
      AccountOrdersScreen(title: l10n.accountMyOrders),
    );

    return SignedInAccountPage(
      profile: AccountProfileCard(user: user),
      children: [
        AccountSection.shortcuts(
          title: l10n.accountMyOrders,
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
                  title: l10n.accountMyOrders,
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
                  title: l10n.accountMyOrders,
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
                  title: l10n.accountMyOrders,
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
                  title: l10n.accountMyOrders,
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
                  title: l10n.accountMyOrders,
                  initialIndex: 5,
                ),
              ),
            ),
          ],
        ),
        AccountSection.shortcuts(
          title: l10n.accountMyActivity,
          items: [
            AccountItem(
              Icons.send_outlined,
              l10n.accountPartRequests,
              () => openAccountPage(
                context,
                AccountEmptyScreen(
                  title: l10n.accountPartRequests,
                  icon: Icons.send_outlined,
                  message: l10n.accountEmptyRequests,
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
            AccountItem(
              Icons.directions_car_outlined,
              l10n.accountMyVehicles,
              () => openAccountPage(
                context,
                AccountEmptyScreen(
                  title: l10n.accountMyVehicles,
                  icon: Icons.directions_car_outlined,
                  message: l10n.accountEmptyVehicles,
                ),
              ),
            ),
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
          ],
        ),
        AccountSection.menu(
          title: l10n.accountMyAccount,
          items: [
            AccountItem(
              Icons.person_outline_rounded,
              l10n.accountPersonalInfo,
              () => openAccountPage(context, const EditProfileScreen()),
            ),
            AccountItem(
              Icons.location_on_outlined,
              l10n.accountSavedAddresses,
              () => openAccountPage(
                context,
                AccountEmptyScreen(
                  title: l10n.accountSavedAddresses,
                  icon: Icons.location_on_outlined,
                  message: l10n.accountEmptyAddresses,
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
