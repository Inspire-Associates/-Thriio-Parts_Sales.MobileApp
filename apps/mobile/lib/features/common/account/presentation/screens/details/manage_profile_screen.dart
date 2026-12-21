import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../../../l10n/app_localizations.dart';
import '../../../../auth/presentation/providers/current_user_provider.dart';
import '../../widgets/account_section.dart';
import '../../../../auth/domain/repositories/auth_repository.dart';
import '../../widgets/editable_photo.dart';
import '../../widgets/password_section.dart';
import 'account_detail_scaffold.dart';
import 'business_forms.dart';
import 'edit_profile_screen.dart';

/// Everything a workshop manages about itself: business details,
/// addresses and password, each on its own page.
class ManageProfileScreen extends ConsumerWidget {
  const ManageProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider);

    void open(Widget page) => openAccountPage(context, page);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.accountManageProfile)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.only(top: 10, bottom: 28),
              children: [
                if (user != null) ...[
                  Center(
                    child: EditablePhoto(
                      kind: AccountImage.logo,
                      user: user,
                      size: 96,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Without a name, the display name is the email shown below.
                  if (user.displayName != user.email)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 4),
                      child: Text(
                        user.displayName,
                        textAlign: TextAlign.center,
                        style: AppTypography.pageHeading.copyWith(fontSize: 21),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: '${user.email}  '),
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: Icon(
                              Icons.verified_rounded,
                              size: 17,
                              color: AppColors.darkTeal,
                              semanticLabel: l10n.accountEmailVerified,
                            ),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                      style: AppTypography.supporting.copyWith(fontSize: 14),
                    ),
                  ),
                ],
                AccountSection.menu(
                  title: l10n.accountBusinessDetails,
                  items: [
                    AccountItem(
                      Icons.home_repair_service_outlined,
                      l10n.accountWorkshopInfo,
                      () => open(const WorkshopInformationScreen()),
                    ),
                    AccountItem(
                      Icons.badge_outlined,
                      l10n.accountRepresentative,
                      () => open(
                        EditProfileScreen(title: l10n.accountRepresentative),
                      ),
                    ),
                    AccountItem(
                      Icons.assignment_outlined,
                      l10n.accountRegistrationVat,
                      () => open(const BusinessRegistrationScreen()),
                    ),
                  ],
                ),
                AccountSection.menu(
                  title: l10n.accountAddresses,
                  items: [
                    AccountItem(
                      Icons.location_on_outlined,
                      l10n.accountBillingDelivery,
                      () => open(const AddressManagementScreen()),
                    ),
                  ],
                ),
                const PasswordSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
