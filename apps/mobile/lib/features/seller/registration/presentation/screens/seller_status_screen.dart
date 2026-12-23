import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../common/account/presentation/screens/details/account_detail_scaffold.dart';
import '../../../../common/account/presentation/screens/details/support_screens.dart';
import '../../../../common/auth/presentation/providers/current_user_provider.dart';
import '../../domain/seller_application.dart';
import '../providers/seller_providers.dart';
import '../widgets/seller_profile_photo.dart';
import '../widgets/seller_ui.dart';

/// Seller registration, screen 3 of 3: "Verification Status".
class SellerStatusScreen extends ConsumerWidget {
  const SellerStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final application = ref.watch(sellerApplicationProvider);

    return switch (application) {
      AsyncData(:final value) => _StatusView(application: value),
      AsyncError(:final error) => SellerLoadError(
        error: error,
        onRetry: () => ref.invalidate(sellerApplicationProvider),
      ),
      _ => const SellerLoading(),
    };
  }
}

class _StatusView extends ConsumerWidget {
  const _StatusView({required this.application});

  final SellerApplication application;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a', locale);
    String? date(DateTime? value) =>
        value == null ? null : dateFormat.format(value);

    final status = application.status;

    return RefreshIndicator(
      color: SellerColors.purple,
      onRefresh: () => ref.refresh(sellerApplicationProvider.future),
      child: SellerScaffold(
        children: [
          SellerPageHeader(
            icon: Icons.verified_user_outlined,
            iconColor: SellerColors.purple,
            title: l10n.sellerStatusTitle,
            subtitle: l10n.sellerStatusSubtitle,
            image: SellerAssets.statusHeader,
            divider: true,
          ),
          SellerCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [_BusinessSummary(application: application)],
            ),
          ),
          SellerCard(
            padding: const EdgeInsets.fromLTRB(10, 16, 10, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Timeline(
                  steps: [
                    _TimelineStep(
                      label: l10n.sellerTimelineSubmitted,
                      detail: date(application.submittedAt),
                      state: application.submittedAt != null
                          ? _StepState.done
                          : _StepState.waiting,
                      icon: Icons.check_rounded,
                    ),
                    _TimelineStep(
                      label: l10n.sellerTimelineReview,
                      detail:
                          date(application.reviewStartedAt) ??
                          (status == SellerStatus.submitted ||
                                  status == SellerStatus.underReview
                              ? l10n.sellerTimelineInProgress
                              : null),
                      state: switch (status) {
                        SellerStatus.verified ||
                        SellerStatus.rejected => _StepState.done,
                        SellerStatus.submitted ||
                        SellerStatus.underReview => _StepState.active,
                        SellerStatus.draft => _StepState.waiting,
                      },
                      icon: Icons.schedule_rounded,
                    ),
                    _TimelineStep(
                      label: l10n.sellerTimelineVerified,
                      detail: date(application.verifiedAt),
                      state: status == SellerStatus.verified
                          ? _StepState.done
                          : _StepState.waiting,
                      icon: Icons.verified_rounded,
                    ),
                  ],
                ),
              ],
            ),
          ),
          _StatusBanner(status: status),
          _SubmittedDocuments(application: application),
          const SizedBox(height: 4),
          FilledButton.icon(
            onPressed: () => context.go(
              AppRoutes.homeFor(ref.read(currentUserProvider)?.role),
            ),
            icon: const Icon(Icons.home_outlined),
            label: Text(l10n.sellerBackHome),
            style: FilledButton.styleFrom(
              backgroundColor: SellerColors.navyButton,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(58),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              textStyle: const TextStyle(
                fontFamily: AppTypography.headingFont,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${l10n.sellerNeedHelp} ',
                style: const TextStyle(color: SellerColors.text),
              ),
              TextButton(
                onPressed: () => openAccountPage(context, const HelpScreen()),
                style: TextButton.styleFrom(
                  foregroundColor: SellerColors.purple,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  textStyle: const TextStyle(fontWeight: FontWeight.w700),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.sellerContactSupport),
                    const Icon(Icons.chevron_right_rounded, size: 20),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BusinessSummary extends StatelessWidget {
  const _BusinessSummary({required this.application});

  final SellerApplication application;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final details = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SellerProfilePhoto(size: 96),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                application.businessName,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: SellerColors.title,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.sellerApplicationId(application.applicationId),
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: SellerColors.text,
                ),
              ),
              SellerInfoLine(
                icon: Icons.location_on_outlined,
                text: application.shortAddress,
              ),
              SellerInfoLine(
                icon: Icons.build_outlined,
                text: businessTypeLabel(l10n, application.businessType),
              ),
            ],
          ),
        ),
      ],
    );

    final chip = sellerStatusChip(l10n, application.status, large: true);

    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        if (constraints.maxWidth < 460 || scale > 1.25) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [details, const SizedBox(height: 12), chip],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: details),
            const SizedBox(width: 10),
            chip,
          ],
        );
      },
    );
  }
}

/// The big chip next to the business: Under Review, Verified...
SellerStatusChip sellerStatusChip(
  AppLocalizations l10n,
  SellerStatus status, {
  bool large = false,
}) {
  return switch (status) {
    SellerStatus.draft => SellerStatusChip(
      label: l10n.sellerChipDraft,
      tone: SellerChipTone.grey,
      icon: Icons.edit_note_rounded,
      large: large,
    ),
    SellerStatus.submitted || SellerStatus.underReview => SellerStatusChip(
      label: l10n.sellerChipUnderReview,
      tone: SellerChipTone.amber,
      icon: Icons.schedule_rounded,
      large: large,
    ),
    SellerStatus.verified => SellerStatusChip(
      label: l10n.sellerChipVerified,
      tone: SellerChipTone.green,
      icon: Icons.verified_rounded,
      large: large,
    ),
    SellerStatus.rejected => SellerStatusChip(
      label: l10n.sellerChipRejected,
      tone: SellerChipTone.red,
      icon: Icons.error_outline_rounded,
      large: large,
    ),
  };
}

enum _StepState { done, active, waiting }

class _TimelineStep {
  const _TimelineStep({
    required this.label,
    required this.state,
    required this.icon,
    this.detail,
  });

  final String label;
  final String? detail;
  final _StepState state;
  final IconData icon;
}

/// Submitted -> Under Review -> Verified, joined by dashed lines.
class _Timeline extends StatelessWidget {
  const _Timeline({required this.steps});

  final List<_TimelineStep> steps;

  @override
  Widget build(BuildContext context) {
    Widget dot(_TimelineStep step) {
      final (Color fill, Color iconColor) = switch (step.state) {
        _StepState.done => (SellerColors.teal, Colors.white),
        _StepState.active => (SellerColors.purple, Colors.white),
        _StepState.waiting => (SellerColors.card, SellerColors.muted),
      };
      return Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: fill,
          border: step.state == _StepState.waiting
              ? Border.all(color: SellerColors.muted, width: 1.6)
              : null,
        ),
        child: Icon(
          step.state == _StepState.active ? step.icon : Icons.check_rounded,
          color: iconColor,
          size: 26,
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          if (i > 0)
            const Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: 22),
                child: _DashedLine(),
              ),
            ),
          SizedBox(
            width: 96,
            child: Semantics(
              container: true,
              child: Column(
                children: [
                  dot(steps[i]),
                  const SizedBox(height: 8),
                  Text(
                    steps[i].label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: steps[i].state == _StepState.waiting
                          ? SellerColors.muted
                          : SellerColors.title,
                    ),
                  ),
                  if (steps[i].detail != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      steps[i].detail!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.3,
                        color: steps[i].state == _StepState.active
                            ? SellerColors.purple
                            : SellerColors.text,
                        fontWeight: steps[i].state == _StepState.active
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _DashedLine extends StatelessWidget {
  const _DashedLine();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = (constraints.maxWidth / 8).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < count; i++)
              Container(width: 4, height: 2, color: SellerColors.fieldBorder),
          ],
        );
      },
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.status});

  final SellerStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final (String title, String body, Color background) = switch (status) {
      SellerStatus.draft => (
        l10n.sellerBannerDraftTitle,
        l10n.sellerBannerDraftBody,
        SellerColors.purpleSoft,
      ),
      SellerStatus.submitted || SellerStatus.underReview => (
        l10n.sellerBannerReviewTitle,
        l10n.sellerBannerReviewBody,
        const Color(0xFFF2EEFF),
      ),
      SellerStatus.verified => (
        l10n.sellerBannerVerifiedTitle,
        l10n.sellerBannerVerifiedBody,
        SellerColors.greenSoft,
      ),
      SellerStatus.rejected => (
        l10n.sellerBannerRejectedTitle,
        l10n.sellerBannerRejectedBody,
        SellerColors.redSoft,
      ),
    };

    final canEdit = status.isEditable;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(12, 16, 16, 16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ExcludeSemantics(
            child: Image.asset(
              SellerAssets.underReview,
              width: 104,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const SizedBox(width: 0),
            ),
          ),
          Container(
            width: 1.5,
            height: 92,
            margin: const EdgeInsets.symmetric(horizontal: 12),
            color: SellerColors.purple.withValues(alpha: 0.25),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: AppTypography.headingFont,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: SellerColors.title,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: SellerColors.text,
                  ),
                ),
                if (canEdit) ...[
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () =>
                        context.pushReplacement(AppRoutes.sellerVerification),
                    style: FilledButton.styleFrom(
                      backgroundColor: SellerColors.purple,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(l10n.sellerUpdateApplication),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SubmittedDocuments extends StatelessWidget {
  const _SubmittedDocuments({required this.application});

  final SellerApplication application;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final rows = [
      (SellerDocumentType.businessRegistration, l10n.sellerDocBusinessReg),
      (SellerDocumentType.taxCertificate, l10n.sellerDocTax),
      (SellerDocumentType.representativeId, l10n.sellerDocId),
    ];

    return SellerCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SellerSectionHeader(
            icon: Icons.folder_copy_outlined,
            title: l10n.sellerSubmittedDocs,
          ),
          for (final (type, title) in rows)
            _DocumentLine(title: title, document: application.document(type)),
        ],
      ),
    );
  }
}

class _DocumentLine extends StatelessWidget {
  const _DocumentLine({required this.title, required this.document});

  final String title;
  final SellerDocument? document;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final doc = document;

    final chip = switch (doc?.status) {
      null => SellerStatusChip(
        label: l10n.sellerChipDraft,
        tone: SellerChipTone.grey,
      ),
      DocumentReviewStatus.pending => SellerStatusChip(
        label: l10n.sellerDocPending,
        tone: SellerChipTone.amber,
        icon: Icons.schedule_rounded,
      ),
      DocumentReviewStatus.approved => SellerStatusChip(
        label: l10n.sellerDocApproved,
        tone: SellerChipTone.green,
        icon: Icons.check_circle_rounded,
      ),
      DocumentReviewStatus.rejected => SellerStatusChip(
        label: l10n.sellerDocRejected,
        tone: SellerChipTone.red,
        icon: Icons.error_outline_rounded,
      ),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: SellerColors.purpleSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              doc == null
                  ? Icons.insert_drive_file_outlined
                  : doc.isPdf
                  ? Icons.picture_as_pdf_outlined
                  : Icons.image_outlined,
              color: SellerColors.purple,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: SellerColors.title,
                  ),
                ),
                if (doc != null)
                  Text(
                    '${doc.fileName} · ${formatFileSize(doc.size)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: SellerColors.muted,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          chip,
        ],
      ),
    );
  }
}
