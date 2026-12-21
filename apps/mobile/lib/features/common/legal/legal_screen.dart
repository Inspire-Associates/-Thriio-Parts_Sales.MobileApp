import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../l10n/app_localizations.dart';
import 'legal_texts.dart';

enum LegalDocument { terms, privacy }

/// Opens the Terms of Service or the Privacy Policy, in the app's language.
void openLegalDocument(BuildContext context, LegalDocument document) {
  Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(builder: (_) => LegalScreen(document: document)),
  );
}

class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.document});

  final LegalDocument document;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final french = Localizations.localeOf(context).languageCode == 'fr';

    final (title, sections) = switch (document) {
      LegalDocument.terms => (l10n.accountTerms, french ? termsFr : termsEn),
      LegalDocument.privacy => (
        l10n.accountPrivacyPolicy,
        french ? privacyFr : privacyEn,
      ),
    };

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: SelectionArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.lavender,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      l10n.legalDraftNotice,
                      style: AppTypography.supporting.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  for (final section in sections) ...[
                    const SizedBox(height: 22),
                    Semantics(
                      header: true,
                      child: Text(
                        section.title,
                        style: AppTypography.sectionHeading.copyWith(
                          fontSize: 17,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      section.body,
                      style: AppTypography.body.copyWith(
                        fontSize: 14,
                        height: 1.55,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The two "read it" links shown under a terms checkbox.
class LegalLinks extends StatelessWidget {
  const LegalLinks({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    Widget link(String label, LegalDocument document) => TextButton(
      onPressed: () => openLegalDocument(context, document),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.darkPurple,
        minimumSize: const Size(48, 44),
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 13,
          fontWeight: FontWeight.w700,
          decoration: TextDecoration.underline,
        ),
      ),
      child: Text(label),
    );

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 4,
      children: [
        link(l10n.accountTerms, LegalDocument.terms),
        link(l10n.accountPrivacyPolicy, LegalDocument.privacy),
      ],
    );
  }
}
