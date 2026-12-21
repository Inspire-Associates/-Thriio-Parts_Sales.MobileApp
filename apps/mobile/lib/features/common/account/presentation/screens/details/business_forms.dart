import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../../../l10n/app_localizations.dart';
import '../../../../../../shared/widgets/buttons/app_primary_button.dart';
import '../../../../auth/domain/entities/account_details.dart';
import '../../../../auth/domain/entities/workshop_registration.dart';
import '../../../../auth/domain/repositories/auth_repository.dart';
import '../../../../auth/presentation/providers/auth_repository_provider.dart';
import '../../../../auth/presentation/widgets/auth_ui.dart';
import '../../../../registration/presentation/providers/postal_code_provider.dart';
import '../../../../registration/presentation/widgets/address_fields.dart';
import '../../../../registration/presentation/widgets/authorized_id_upload.dart';
import '../../../application/account_controller.dart';
import 'account_detail_scaffold.dart';

/// Loads the workshop and shows [builder], or a note if there is none.
class _WorkshopLoader extends StatelessWidget {
  const _WorkshopLoader({required this.title, required this.builder});

  final String title;
  final Widget Function(WorkshopDetails workshop) builder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AccountDetailsLoader(
      title: title,
      builder: (details) {
        final workshop = details.workshop;
        return [
          workshop == null
              ? Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    l10n.accountNoWorkshop,
                    textAlign: TextAlign.center,
                    style: AppTypography.body,
                  ),
                )
              : builder(workshop),
        ];
      },
    );
  }
}

/// Saves [update], reloads the account and goes back, with a message either
/// way. Returns when the request has finished.
Future<void> _saveWorkshop(
  BuildContext context,
  WidgetRef ref,
  WorkshopUpdate update,
) async {
  final l10n = AppLocalizations.of(context);
  final navigator = Navigator.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final container = ProviderScope.containerOf(context, listen: false);

  try {
    await ref.read(authRepositoryProvider).updateWorkshop(update);
    container.invalidate(accountDetailsProvider);

    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.accountChangesSaved),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary,
      ),
    );
    if (context.mounted) navigator.pop();
  } on AuthFailure catch (failure) {
    if (context.mounted) {
      showAuthSnackBar(context, authFailureMessage(l10n, failure));
    }
  }
}

// ==========================================
// Workshop information
// ==========================================

class WorkshopInformationScreen extends StatelessWidget {
  const WorkshopInformationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _WorkshopLoader(
      title: AppLocalizations.of(context).accountWorkshopInfo,
      builder: (workshop) => _WorkshopInformationForm(workshop),
    );
  }
}

class _WorkshopInformationForm extends ConsumerStatefulWidget {
  const _WorkshopInformationForm(this.workshop);

  final WorkshopDetails workshop;

  @override
  ConsumerState<_WorkshopInformationForm> createState() =>
      _WorkshopInformationFormState();
}

class _WorkshopInformationFormState
    extends ConsumerState<_WorkshopInformationForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.workshop.name);
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    await _saveWorkshop(context, ref, WorkshopUpdate(name: _name.text.trim()));
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final code = widget.workshop.country;
    final country = SupportedCountry.values
        .where((c) => c.isoCode == code)
        .firstOrNull;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _name,
            enabled: !_saving,
            maxLength: 160,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: l10n.accountWorkshopName,
              counterText: '',
              prefixIcon: const Icon(
                Icons.storefront_outlined,
                color: AppColors.darkTeal,
              ),
            ),
            validator: (value) =>
                (value?.trim() ?? '').isEmpty ? l10n.fieldRequired : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            initialValue: country == null ? code : countryName(l10n, country),
            enabled: false,
            decoration: InputDecoration(
              labelText: l10n.countryLabel,
              helperText: l10n.accountCountryLocked,
              helperMaxLines: 3,
              prefixIcon: const Icon(
                Icons.public_rounded,
                color: AppColors.darkTeal,
              ),
            ),
          ),
          const SizedBox(height: 28),
          AppPrimaryButton(
            text: l10n.accountSaveChanges,
            width: double.infinity,
            height: 50,
            isLoading: _saving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}

// ==========================================
// Business registration & VAT
// ==========================================

class BusinessRegistrationScreen extends StatelessWidget {
  const BusinessRegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _WorkshopLoader(
      title: AppLocalizations.of(context).accountRegistrationVat,
      builder: (workshop) => _RegistrationForm(workshop),
    );
  }
}

/// Read only: the SIRET / company number and VAT number are checked at
/// registration and can't be changed from the app.
class _RegistrationForm extends StatelessWidget {
  const _RegistrationForm(this.workshop);

  final WorkshopDetails workshop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isFrance = workshop.country == SupportedCountry.fr.isoCode;
    final vat = workshop.vatNumber;

    Widget lockedField(String label, String value, IconData icon) {
      return TextFormField(
        initialValue: value,
        enabled: false,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppColors.darkTeal),
          suffixIcon: const Icon(
            Icons.lock_outline_rounded,
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        lockedField(
          isFrance ? l10n.siretLabel : l10n.companyNumberLabel,
          workshop.companyNumber,
          Icons.badge_outlined,
        ),
        const SizedBox(height: 16),
        lockedField(
          l10n.vatLabel,
          vat == null || vat.isEmpty ? '—' : vat,
          Icons.receipt_long_outlined,
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.info_outline_rounded,
              size: 20,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.accountRegistrationLocked,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _AuthorizedIdSection(workshop.authorizedId),
      ],
    );
  }
}

/// The authorized person's ID: upload (workshops registered before it was
/// required) or replace.
class _AuthorizedIdSection extends ConsumerStatefulWidget {
  const _AuthorizedIdSection(this.initial);

  final AuthorizedIdDocument? initial;

  @override
  ConsumerState<_AuthorizedIdSection> createState() =>
      _AuthorizedIdSectionState();
}

class _AuthorizedIdSectionState extends ConsumerState<_AuthorizedIdSection> {
  late AuthorizedIdDocument? _document = widget.initial;
  bool _busy = false;

  Future<void> _upload() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context, listen: false);

    final picked = await pickDocument(context, ref);
    if (picked == null || !mounted) return;

    setState(() => _busy = true);
    try {
      final saved = await ref
          .read(authRepositoryProvider)
          .replaceAuthorizedId(picked.bytes, fileName: picked.fileName);
      if (!mounted) return;
      setState(() => _document = saved);
      container.invalidate(accountDetailsProvider);
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.authorizedIdSaved),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primary,
        ),
      );
    } on AuthFailure catch (failure) {
      if (mounted) showAuthSnackBar(context, authFailureMessage(l10n, failure));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final document = _document;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (document == null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  size: 20,
                  color: AppColors.error,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.authorizedIdAddLater,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        AuthorizedIdUploadTile(
          document: document,
          busy: _busy,
          onPick: _upload,
          statusLabel: document == null
              ? null
              : switch (document.status) {
                  'APPROVED' => l10n.sellerDocApproved,
                  'REJECTED' => l10n.sellerDocRejected,
                  _ => l10n.sellerDocPending,
                },
        ),
      ],
    );
  }
}

// ==========================================
// Billing & delivery addresses
// ==========================================

class AddressManagementScreen extends StatelessWidget {
  const AddressManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _WorkshopLoader(
      title: AppLocalizations.of(context).accountBillingDelivery,
      builder: (workshop) => _AddressesForm(workshop),
    );
  }
}

class _AddressesForm extends ConsumerStatefulWidget {
  const _AddressesForm(this.workshop);

  final WorkshopDetails workshop;

  @override
  ConsumerState<_AddressesForm> createState() => _AddressesFormState();
}

class _AddressesFormState extends ConsumerState<_AddressesForm> {
  final _formKey = GlobalKey<FormState>();
  late final _billing = _controllers(widget.workshop.billingAddress);
  late final _delivery = _controllers(widget.workshop.deliveryAddress);
  late bool _same = _equal(
    widget.workshop.billingAddress,
    widget.workshop.deliveryAddress,
  );
  bool _saving = false;

  static AddressFormControllers _controllers(AddressDetails address) {
    return AddressFormControllers()..fill(address.toPostal());
  }

  static bool _equal(AddressDetails a, AddressDetails b) =>
      a.streetNumber == b.streetNumber &&
      a.line1 == b.line1 &&
      (a.line2 ?? '') == (b.line2 ?? '') &&
      a.postalCode == b.postalCode &&
      a.city == b.city &&
      a.country == b.country;

  static AddressDetails _details(AddressFormControllers controllers) {
    return AddressDetails.fromPostal(controllers.toAddress());
  }

  @override
  void dispose() {
    _billing.dispose();
    _delivery.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);

    try {
      // The postal-code check needs the bundled lists.
      await ref.read(postalCodeDirectoryProvider.future);
      if (!mounted) return;
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || !(_formKey.currentState?.validate() ?? false)) return;

      final billing = _details(_billing);
      await _saveWorkshop(
        context,
        ref,
        WorkshopUpdate(
          billingAddress: billing,
          deliveryAddress: _same ? billing : _details(_delivery),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final postalCodes = ref.watch(postalCodeDirectoryProvider).value;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DetailCard(
            title: l10n.accountBillingAddress,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: AddressFields(
                  controllers: _billing,
                  postalCodes: postalCodes,
                  enabled: !_saving,
                  onCountryChanged: (country) =>
                      setState(() => _billing.country = country),
                ),
              ),
            ],
          ),
          DetailCard(
            title: l10n.accountDeliveryAddress,
            children: [
              SwitchListTile(
                value: _same,
                onChanged: _saving
                    ? null
                    : (value) => setState(() => _same = value),
                activeTrackColor: AppColors.darkTeal,
                title: Text(
                  l10n.deliverySameAsBilling,
                  style: AppTypography.navigation,
                ),
              ),
              if (!_same)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: AddressFields(
                    controllers: _delivery,
                    postalCodes: postalCodes,
                    enabled: !_saving,
                    onCountryChanged: (country) =>
                        setState(() => _delivery.country = country),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          AppPrimaryButton(
            text: l10n.accountSaveChanges,
            width: double.infinity,
            height: 50,
            isLoading: _saving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
