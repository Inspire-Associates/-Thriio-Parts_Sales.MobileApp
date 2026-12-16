import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../l10n/app_localizations.dart';
import '../widgets/account_section.dart';
import '../widgets/auth_options_sheet.dart';
import '../widgets/guest_login_card.dart';
import 'account_page.dart';
import 'details/account_detail_scaffold.dart';
import 'details/support_screens.dart';
import 'details/account_empty_screen.dart';

class GuestAccountScreen extends StatelessWidget {
  const GuestAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    void signIn() => showAuthOptionsSheet(context);

    return AccountPage(
      header: const GuestLoginCard(),
      children: [
        AccountSection.shortcuts(
          title: l10n.accountMyOrders,
          onViewAll: signIn,
          items: [
            AccountItem(Icons.credit_card_outlined, l10n.accountToPay, signIn),
            AccountItem(Icons.inventory_2_outlined, l10n.accountToShip, signIn),
            AccountItem(
              Icons.local_shipping_outlined,
              l10n.accountShipped,
              signIn,
            ),
            AccountItem(
              Icons.rate_review_outlined,
              l10n.accountToReview,
              signIn,
            ),
            AccountItem(
              Icons.assignment_return_outlined,
              l10n.accountReturns,
              signIn,
            ),
          ],
        ),
        AccountSection.shortcuts(
          title: l10n.accountMyActivity,
          items: [
            AccountItem(Icons.send_outlined, l10n.accountPartRequests, signIn),
            AccountItem(
              Icons.favorite_border_rounded,
              l10n.accountSavedParts,
              signIn,
            ),
            AccountItem(
              Icons.directions_car_outlined,
              l10n.accountMyVehicles,
              signIn,
            ),
            AccountItem(
              Icons.receipt_long_outlined,
              l10n.accountInvoices,
              signIn,
            ),
          ],
        ),
        AccountSection.menu(
          title: l10n.accountForBusinesses,
          items: [
            AccountItem(
              Icons.home_repair_service_outlined,
              l10n.drawerRegisterWorkshop,
              () => context.push(AppRoutes.workshopRegister),
              subtitle: l10n.drawerRegisterWorkshopSubtitle,
            ),
            AccountItem(
              Icons.storefront_outlined,
              l10n.drawerBecomeSeller,
              () => context.push(AppRoutes.sellerRegister),
              subtitle: l10n.drawerBecomeSellerSubtitle,
            ),
          ],
        ),
        AccountSection.menu(
          title: l10n.accountSupport,
          items: [
            AccountItem(
              Icons.support_agent_outlined,
              l10n.accountHelp,
              () => openAccountPage(context, const HelpScreen()),
            ),
            AccountItem(
              Icons.description_outlined,
              l10n.accountTerms,
              () => openAccountPage(
                context,
                AccountEmptyScreen(
                  title: l10n.accountTerms,
                  icon: Icons.description_outlined,
                  message: l10n.accountLegalPending,
                ),
              ),
            ),
            AccountItem(
              Icons.privacy_tip_outlined,
              l10n.accountPrivacyPolicy,
              () => openAccountPage(
                context,
                AccountEmptyScreen(
                  title: l10n.accountPrivacyPolicy,
                  icon: Icons.privacy_tip_outlined,
                  message: l10n.accountLegalPending,
                ),
              ),
            ),
            AccountItem(
              Icons.info_outline_rounded,
              l10n.accountAbout,
              () => openAccountPage(context, const AboutThriioScreen()),
            ),
          ],
        ),
      ],
    );
  }
}
