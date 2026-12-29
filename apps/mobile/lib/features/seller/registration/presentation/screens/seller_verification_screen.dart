import 'package:file_picker/file_picker.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../core/utils/form_validators.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../common/auth/domain/repositories/auth_repository.dart';
import '../../../../common/auth/presentation/widgets/auth_ui.dart';
import '../../../../common/legal/legal_screen.dart';
import '../../domain/seller_application.dart';
import '../providers/seller_providers.dart';
import '../widgets/seller_profile_photo.dart';
import '../widgets/seller_ui.dart';
import 'seller_business_details_screen.dart';

/// Seller registration, screen 2 of 3: "Business Verification".
class SellerVerificationScreen extends ConsumerWidget {
  const SellerVerificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final application = ref.watch(sellerApplicationProvider);

    return switch (application) {
      AsyncData(:final value) when !value.status.isEditable =>
        // Already sent: the status screen is the place to be.
        const _Redirect(to: AppRoutes.sellerStatus),
      AsyncData(:final value) => _VerificationForm(
        key: ValueKey(value.applicationId),
        initial: value,
      ),
      AsyncError(:final error) => SellerLoadError(
        error: error,
        onRetry: () => ref.invalidate(sellerApplicationProvider),
      ),
      _ => const SellerLoading(),
    };
  }
}

class _Redirect extends StatefulWidget {
  const _Redirect({required this.to});

  final String to;

  @override
  State<_Redirect> createState() => _RedirectState();
}

class _RedirectState extends State<_Redirect> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.pushReplacement(widget.to);
    });
  }

  @override
  Widget build(BuildContext context) => const SellerLoading();
}

class _VerificationForm extends ConsumerStatefulWidget {
  const _VerificationForm({super.key, required this.initial});

  final SellerApplication initial;

  @override
  ConsumerState<_VerificationForm> createState() => _VerificationFormState();
}

class _VerificationFormState extends ConsumerState<_VerificationForm> {
  static const int _maxFileBytes = 10 * 1024 * 1024;
  static final RegExp _siretPattern = RegExp(r'^\d{14}$');

  final _formKey = GlobalKey<FormState>();
  late SellerApplication _application = widget.initial;
  late final _registration = TextEditingController(
    text: widget.initial.registrationNumber,
  );
  late final _vatNumber = TextEditingController(text: widget.initial.vatNumber);
  bool _accepted = false;
  bool _confirmError = false;
  bool _submitting = false;

  /// The document being uploaded, removed or opened.
  SellerDocumentType? _busyDocument;

  late final TapGestureRecognizer _termsTap = TapGestureRecognizer()
    ..onTap = () => openLegalDocument(context, LegalDocument.terms);

  bool get _isFrance => _application.address.country == 'FR';

  bool get _busy => _submitting || _busyDocument != null;

  @override
  void dispose() {
    _registration.dispose();
    _vatNumber.dispose();
    _termsTap.dispose();
    super.dispose();
  }

  // =========================
  // Actions
  // =========================

  Future<void> _editDetails() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => SellerBusinessDetailsScreen(initial: _application),
      ),
    );
    if (saved != true || !mounted) return;
    final fresh = await _guard(
      () => ref.read(sellerRepositoryProvider).fetchApplication(),
    );
    if (fresh != null && mounted) setState(() => _application = fresh);
  }

  Future<void> _upload(SellerDocumentType type) async {
    final l10n = AppLocalizations.of(context);

    final PlatformFile? file;
    try {
      file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
      );
    } catch (_) {
      if (mounted) showAuthSnackBar(context, l10n.sellerFileInvalid);
      return;
    }
    if (file == null || !mounted) return;

    final size = file.lengthSync() ?? await file.length();
    if (size != null && size > _maxFileBytes) {
      if (mounted) showAuthSnackBar(context, l10n.sellerFileTooLarge);
      return;
    }

    setState(() => _busyDocument = type);
    final bytes = await file.readAsBytes();
    final updated = await _guard(
      () => ref
          .read(sellerRepositoryProvider)
          .uploadDocument(type, bytes, fileName: file!.name),
    );
    if (!mounted) return;
    setState(() {
      _busyDocument = null;
      if (updated != null) _application = updated;
    });
  }

  Future<void> _remove(SellerDocumentType type) async {
    final l10n = AppLocalizations.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: SellerColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(l10n.sellerDeleteDocument),
        content: Text(l10n.sellerDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.sellerCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(backgroundColor: SellerColors.red),
            child: Text(l10n.sellerDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busyDocument = type);
    final updated = await _guard(
      () => ref.read(sellerRepositoryProvider).removeDocument(type),
    );
    if (!mounted) return;
    setState(() {
      _busyDocument = null;
      if (updated != null) _application = updated;
    });
  }

  Future<void> _view(SellerDocument document) async {
    final l10n = AppLocalizations.of(context);

    setState(() => _busyDocument = document.type);
    final link = await _guard(
      () => ref.read(sellerRepositoryProvider).documentLink(document.type),
      notAvailableMessage: l10n.sellerViewNeedsServer,
    );
    if (!mounted) return;
    setState(() => _busyDocument = null);
    if (link == null) return;

    if (document.isPdf) {
      final opened = await launchUrl(
        link,
        mode: LaunchMode.externalApplication,
      );
      if (!opened && mounted) {
        showAuthSnackBar(context, l10n.sellerViewNeedsServer);
      }
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: SellerColors.card,
        insetPadding: const EdgeInsets.all(18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 4, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      document.fileName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: SellerColors.title,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: MaterialLocalizations.of(dialogContext)
                        .closeButtonTooltip,
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
                child: InteractiveViewer(
                  child: Image.network(
                    link.toString(),
                    fit: BoxFit.contain,
                    loadingBuilder: (context, child, progress) =>
                        progress == null
                        ? child
                        : const SizedBox(
                            height: 220,
                            child: Center(child: CircularProgressIndicator()),
                          ),
                    errorBuilder: (_, _, _) => Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(l10n.sellerLoadError),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final formOk = _formKey.currentState?.validate() ?? false;
    setState(() => _confirmError = !_accepted);
    if (!formOk || !_accepted) return;

    if (!_application.hasAllDocuments) {
      showAuthSnackBar(context, l10n.sellerDocumentsMissing);
      return;
    }
    FocusScope.of(context).unfocus();

    setState(() => _submitting = true);
    final submitted = await _guard(
      () => ref
          .read(sellerRepositoryProvider)
          .submit(
            SellerVerificationSubmission(
              registrationNumber: _registration.text.trim(),
              // Every seller must be VAT registered.
              vatRegistered: true,
              vatNumber: FormRules.normalizeVat(_vatNumber.text),
              acceptedTerms: _accepted,
            ),
          ),
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (submitted == null) return;

    ref.invalidate(sellerApplicationProvider);
    context.pushReplacement(AppRoutes.sellerStatus);
    showAuthSnackBar(context, l10n.sellerSubmitted);
  }

  /// Runs [action]; on failure shows the message and returns null.
  Future<T?> _guard<T>(
    Future<T> Function() action, {
    String? notAvailableMessage,
  }) async {
    final l10n = AppLocalizations.of(context);
    try {
      return await action();
    } on AuthFailure catch (failure) {
      if (mounted && failure.reason != AuthFailureReason.cancelled) {
        showAuthSnackBar(
          context,
          failure.reason == AuthFailureReason.notAvailable &&
                  notAvailableMessage != null
              ? notAvailableMessage
              : authFailureMessage(l10n, failure),
        );
      }
      return null;
    }
  }

  // =========================
  // Validators
  // =========================

  String? _validateRegistration(String? value) {
    final l10n = AppLocalizations.of(context);
    final text = (value ?? '').replaceAll(RegExp(r'[\s.-]'), '');
    if (text.isEmpty) return l10n.fieldRequired;
    if (_isFrance && !_siretPattern.hasMatch(text)) {
      return l10n.sellerRegistrationInvalidFr;
    }
    return null;
  }

  String? _validateVat(String? value) =>
      FormRules.validateVat(AppLocalizations.of(context), value);

  // =========================
  // UI
  // =========================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SellerScaffold(
      children: [
        SellerPageHeader(
          icon: Icons.shield_outlined,
          iconColor: SellerColors.purple,
          title: l10n.sellerVerifyTitle,
          subtitle: l10n.sellerVerifySubtitle,
          image: SellerAssets.verificationHeader,
        ),
        SellerStepper(
          labels: [l10n.sellerStepDetails, l10n.sellerStepVerification],
          current: 1,
        ),
        _summary(l10n),
        Form(
          key: _formKey,
          // An error goes as soon as its field is right.
          autovalidateMode: AutovalidateMode.onUserInteractionIfError,
          child: _taxDetails(l10n),
        ),
        _documents(l10n),
        _confirmation(l10n),
        const SizedBox(height: 4),
        SellerPrimaryButton(
          text: l10n.sellerSubmit,
          leadingIcon: Icons.send_rounded,
          isLoading: _submitting,
          onPressed: _busy ? null : _submit,
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.lock_outline_rounded,
              size: 18,
              color: SellerColors.purple,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                l10n.sellerDocsFooter,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: SellerColors.text),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _summary(AppLocalizations l10n) {
    final details = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SellerProfilePhoto(size: 92),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _application.businessName,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: SellerColors.title,
                ),
              ),
              SellerInfoLine(
                icon: Icons.build_outlined,
                text: businessTypeLabel(l10n, _application.businessType),
              ),
              SellerInfoLine(
                icon: Icons.location_on_outlined,
                text: _application.shortAddress,
              ),
            ],
          ),
        ),
      ],
    );

    final actions = Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SellerStatusChip(
          label: l10n.sellerDetailsCompleted,
          tone: SellerChipTone.green,
          icon: Icons.check_circle_rounded,
        ),
        OutlinedButton.icon(
          onPressed: _busy ? null : _editDetails,
          icon: const Icon(Icons.edit_outlined, size: 18),
          label: Text(l10n.sellerEditDetails),
          style: OutlinedButton.styleFrom(
            foregroundColor: SellerColors.purple,
            side: const BorderSide(color: SellerColors.purple),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );

    return SellerCard(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scale = MediaQuery.textScalerOf(context).scale(1);
          if (constraints.maxWidth < 480 || scale > 1.25) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                details,
                const SizedBox(height: 12),
                Align(alignment: Alignment.centerRight, child: actions),
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: details),
              const SizedBox(width: 12),
              SizedBox(width: 190, child: actions),
            ],
          );
        },
      ),
    );
  }

  Widget _taxDetails(AppLocalizations l10n) {
    final registration = SellerTextField(
      label: l10n.sellerRegistrationNumber,
      required: true,
      icon: Icons.badge_outlined,
      hint: _isFrance
          ? l10n.sellerRegistrationHintFr
          : l10n.sellerRegistrationHint,
      controller: _registration,
      enabled: !_busy,
      keyboardType: _isFrance ? TextInputType.number : TextInputType.text,
      textCapitalization: TextCapitalization.characters,
      validator: _validateRegistration,
    );

    final vatNumber = SellerTextField(
      label: l10n.sellerVatNumber,
      required: true,
      icon: Icons.percent_rounded,
      hint: l10n.sellerVatNumberHint,
      controller: _vatNumber,
      enabled: !_busy,
      textCapitalization: TextCapitalization.characters,
      textInputAction: TextInputAction.done,
      validator: _validateVat,
    );

    return SellerCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SellerSectionHeader(
            icon: Icons.description_outlined,
            title: l10n.sellerTaxTitle,
          ),
          SellerFieldRow(left: registration, right: vatNumber),
        ],
      ),
    );
  }

  Widget _documents(AppLocalizations l10n) {
    final rows = [
      (
        SellerDocumentType.businessRegistration,
        Icons.store_outlined,
        l10n.sellerDocBusinessReg,
        l10n.sellerDocBusinessRegHint,
      ),
      (
        SellerDocumentType.taxCertificate,
        Icons.receipt_long_outlined,
        l10n.sellerDocTax,
        l10n.sellerDocTaxHint,
      ),
      (
        SellerDocumentType.representativeId,
        Icons.badge_outlined,
        l10n.sellerDocId,
        l10n.sellerDocIdHint,
      ),
    ];

    return SellerCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SellerSectionHeader(
            icon: Icons.folder_copy_outlined,
            title: l10n.sellerDocsTitle,
            subtitle: l10n.sellerDocsSubtitle,
          ),
          for (final row in rows)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: SellerColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE6E2F5)),
              ),
              child: _DocumentRow(
                icon: row.$2,
                title: row.$3,
                subtitle: row.$4,
                document: _application.document(row.$1),
                busy: _busyDocument == row.$1,
                enabled: !_busy,
                onUpload: () => _upload(row.$1),
                onView: (document) => _view(document),
                onRemove: () => _remove(row.$1),
              ),
            ),
        ],
      ),
    );
  }

  Widget _confirmation(AppLocalizations l10n) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(6, 8, 14, 8),
      decoration: BoxDecoration(
        color: SellerColors.purpleSoft,
        borderRadius: BorderRadius.circular(16),
        border: _confirmError
            ? Border.all(color: SellerColors.red, width: 1.2)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Checkbox(
                value: _accepted,
                activeColor: SellerColors.purple,
                onChanged: _busy
                    ? null
                    : (value) => setState(() {
                        _accepted = value ?? false;
                        if (_accepted) _confirmError = false;
                      }),
              ),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: '${l10n.sellerConfirmText} ',
                    children: [
                      TextSpan(
                        text: l10n.sellerTermsLink,
                        recognizer: _termsTap,
                        style: const TextStyle(
                          color: SellerColors.purple,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const TextSpan(text: '.'),
                    ],
                  ),
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.35,
                    color: SellerColors.title,
                  ),
                ),
              ),
            ],
          ),
          if (_confirmError)
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 2),
              child: Text(
                l10n.sellerConfirmRequired,
                style: const TextStyle(color: SellerColors.red, fontSize: 12.5),
              ),
            ),
        ],
      ),
    );
  }
}

/// One of the three documents: upload button, or the uploaded file with
/// view and delete.
class _DocumentRow extends StatelessWidget {
  const _DocumentRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.document,
    required this.busy,
    required this.enabled,
    required this.onUpload,
    required this.onView,
    required this.onRemove,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final SellerDocument? document;
  final bool busy;
  final bool enabled;
  final VoidCallback onUpload;
  final ValueChanged<SellerDocument> onView;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final uploaded = document;

    final heading = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: SellerColors.purpleSoft,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: SellerColors.purple, size: 28),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SellerFieldLabel(title, required: true),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 13, color: SellerColors.text),
              ),
            ],
          ),
        ),
      ],
    );

    final Widget trailing;
    if (busy) {
      trailing = const Padding(
        padding: EdgeInsets.all(10),
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2.4,
            color: SellerColors.purple,
          ),
        ),
      );
    } else if (uploaded == null) {
      trailing = FilledButton.icon(
        onPressed: enabled ? onUpload : null,
        icon: const Icon(Icons.upload_rounded, size: 20),
        label: Text(l10n.sellerUpload),
        style: FilledButton.styleFrom(
          backgroundColor: SellerColors.purple,
          minimumSize: const Size(120, 46),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      );
    } else {
      trailing = Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _FileChip(document: uploaded),
          SellerStatusChip(
            label: l10n.sellerUploaded,
            tone: SellerChipTone.green,
            icon: Icons.check_circle_rounded,
          ),
          _SquareIconButton(
            icon: Icons.visibility_outlined,
            tooltip: l10n.sellerViewDocument,
            color: SellerColors.purple,
            onPressed: enabled ? () => onView(uploaded) : null,
          ),
          _SquareIconButton(
            icon: Icons.delete_outline_rounded,
            tooltip: l10n.sellerDeleteDocument,
            color: SellerColors.red,
            onPressed: enabled ? onRemove : null,
          ),
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        if (uploaded != null || constraints.maxWidth < 420 || scale > 1.25) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              heading,
              const SizedBox(height: 10),
              Align(
                alignment: uploaded == null
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: trailing,
              ),
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: heading),
            const SizedBox(width: 10),
            trailing,
          ],
        );
      },
    );
  }
}

class _FileChip extends StatelessWidget {
  const _FileChip({required this.document});

  final SellerDocument document;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 230),
      padding: const EdgeInsets.fromLTRB(8, 6, 12, 6),
      decoration: BoxDecoration(
        color: SellerColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SellerColors.fieldBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (document.isPdf)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
              decoration: BoxDecoration(
                color: SellerColors.red,
                borderRadius: BorderRadius.circular(5),
              ),
              child: const Text(
                'PDF',
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            )
          else
            const Icon(
              Icons.image_outlined,
              color: SellerColors.purple,
              size: 24,
            ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  document.fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: SellerColors.title,
                  ),
                ),
                Text(
                  formatFileSize(document.size),
                  style: const TextStyle(
                    fontSize: 12,
                    color: SellerColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SquareIconButton extends StatelessWidget {
  const _SquareIconButton({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, color: color, size: 22),
      style: IconButton.styleFrom(
        fixedSize: const Size(44, 44),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: SellerColors.fieldBorder),
        ),
      ),
    );
  }
}
