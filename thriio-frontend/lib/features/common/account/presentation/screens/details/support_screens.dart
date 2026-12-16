import 'package:flutter/material.dart';

import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../../../l10n/app_localizations.dart';
import '../../../../../../shared/widgets/branding/app_logo.dart';
import '../../../../auth/domain/entities/auth_user.dart';
import 'account_detail_scaffold.dart';

class PrivacySecurityScreen extends StatelessWidget {
  const PrivacySecurityScreen({super.key, required this.user});

  final AuthUser user;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AccountDetailScaffold(
      title: l10n.accountPrivacySecurity,
      children: [
        DetailCard(
          title: l10n.accountSignInSecurity,
          children: [
            DetailRow(l10n.emailLabel, user.email),
            DetailRow(l10n.accountSignInMethod, l10n.accountSignInMethodBody),
          ],
        ),
        DetailCard(
          title: l10n.accountYourData,
          children: [
            DetailRow(l10n.accountWhatWeStore, l10n.accountWhatWeStoreBody),
            DetailRow(l10n.accountYourRights, l10n.accountYourRightsBody),
          ],
        ),
      ],
    );
  }
}

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final questions = [
      (l10n.helpLoginQ, l10n.helpLoginA),
      (l10n.helpCodeQ, l10n.helpCodeA),
      (l10n.helpProfileQ, l10n.helpProfileA),
      (l10n.helpLanguageQ, l10n.helpLanguageA),
      (l10n.helpSiretQ, l10n.helpSiretA),
    ];

    return AccountDetailScaffold(
      title: l10n.accountHelp,
      children: [
        DetailCard(
          children: [
            for (final (question, answer) in questions)
              ExpansionTile(
                shape: const Border(),
                iconColor: AppColors.darkTeal,
                title: Text(question, style: AppTypography.navigation),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    answer,
                    style: AppTypography.body.copyWith(
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class AboutThriioScreen extends StatelessWidget {
  const AboutThriioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AccountDetailScaffold(
      title: l10n.accountAbout,
      children: [
        const SizedBox(height: 24),
        const Center(child: AppLogo(width: 180)),
        const SizedBox(height: 24),
        DetailCard(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                l10n.accountAboutBody,
                style: AppTypography.body.copyWith(fontSize: 15, height: 1.55),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
