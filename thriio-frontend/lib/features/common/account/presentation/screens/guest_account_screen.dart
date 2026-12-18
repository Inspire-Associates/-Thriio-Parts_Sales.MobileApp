import 'package:flutter/material.dart';

import '../../../legal/legal_screen.dart';

import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../buyer/cart/presentation/screens/cart_screen.dart';
import '../../../../buyer/saved_parts/presentation/screens/saved_parts_screen.dart';
import '../widgets/account_section.dart';
import '../widgets/guest_login_card.dart';
import 'account_page.dart';
import 'details/account_detail_scaffold.dart';
import 'details/support_screens.dart';

/// Account tab for someone not logged in: sign-in, saved parts and cart
/// (kept on the phone), business sign-up and support. Orders appear once
/// logged in, on the screen
/// for that kind of account (personal, workshop or seller).
class GuestAccountScreen extends StatelessWidget {
  const GuestAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AccountPage(
      header: const GuestLoginCard(),
      children: [
        // Saved on the phone until they sign in, then kept.
        AccountSection.menu(
          title: l10n.accountMyActivity,
          items: [
            AccountItem(
              Icons.favorite_border_rounded,
              l10n.accountSavedParts,
              () => openAccountPage(context, const SavedPartsScreen()),
            ),
            AccountItem(
              Icons.shopping_cart_outlined,
              l10n.cartTitle,
              () => openAccountPage(context, const CartScreen()),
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
              () => openLegalDocument(context, LegalDocument.terms),
            ),
            AccountItem(
              Icons.privacy_tip_outlined,
              l10n.accountPrivacyPolicy,
              () => openLegalDocument(context, LegalDocument.privacy),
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
