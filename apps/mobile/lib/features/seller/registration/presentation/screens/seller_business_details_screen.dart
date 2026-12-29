import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/form_validators.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../common/auth/domain/entities/workshop_registration.dart';
import '../../../../common/auth/domain/repositories/auth_repository.dart';
import '../../../../common/auth/presentation/providers/auth_repository_provider.dart';
import '../../../../common/auth/presentation/widgets/auth_ui.dart';
import '../../../../common/auth/presentation/widgets/email_verification_step.dart';
import '../../../../common/registration/presentation/providers/postal_code_provider.dart';
import '../../../../common/registration/presentation/widgets/address_autocomplete.dart';
import '../../../../common/registration/domain/phone_number.dart';
import '../../../../common/registration/presentation/widgets/address_fields.dart';
import '../../../../common/registration/presentation/widgets/phone_country_prefix.dart';
import '../../domain/seller_application.dart';
import '../providers/seller_providers.dart';
import '../widgets/seller_ui.dart';

/// Seller registration, screen 1 of 3: "Garage Registration".
///
/// New seller: details -> 4-digit email code -> account created (draft)
/// -> Business Verification, or home with "Save and finish later".
/// With [initial] ("Edit Details" on screen 2) it saves the changes.
class SellerBusinessDetailsScreen extends ConsumerStatefulWidget {
  const SellerBusinessDetailsScreen({super.key, this.initial});

  final SellerApplication? initial;

  @override
  ConsumerState<SellerBusinessDetailsScreen> createState() =>
      _SellerBusinessDetailsScreenState();
}

class _SellerBusinessDetailsScreenState
    extends ConsumerState<SellerBusinessDetailsScreen> {
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static const int _resendSeconds = 120;

  final _formKey = GlobalKey<FormState>();
  late final _businessName = TextEditingController(
    text: widget.initial?.businessName,
  );
  late final _contact = TextEditingController(
    text: widget.initial?.contactName,
  );
  late final _email = TextEditingController(text: widget.initial?.email);
  late final PhoneNumberController _phone = PhoneNumberController(
    initial: widget.initial?.phone,
    fallback: _address.country,
  );
  late final AddressFormControllers _address = () {
    final controllers = AddressFormControllers();
    final initial = widget.initial?.address;
    if (initial != null) controllers.fill(initial.toPostal());
    return controllers;
  }();
  final _code = TextEditingController();

  late SellerBusinessType _type =
      widget.initial?.businessType ?? SellerBusinessType.partsStore;
  SupportedCountry get _country => _address.country;

  bool _isLoading = false;
  bool _verifying = false;
  String? _codeError;

  /// Which button started the save: continue to screen 2, or go home.
  bool _continueAfterSave = true;

  Timer? _resendTimer;
  int _resendRemaining = 0;

  bool get _editing => widget.initial != null;

  String get _emailText => _email.text.trim();

  @override
  void dispose() {
    _resendTimer?.cancel();
    for (final controller in [_businessName, _contact, _email, _code]) {
      controller.dispose();
    }
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  SellerBusinessDetails _details() {
    return SellerBusinessDetails(
      businessName: _businessName.text.trim(),
      businessType: _type,
      contactName: _contact.text.trim(),
      phone: _phone.e164,
      address: _address.toAddress(),
    );
  }

  // =========================
  // Actions
  // =========================

  Future<void> _save({required bool continueAfter}) async {
    // Postal codes are checked against the bundled list: wait for it.
    try {
      await ref.read(postalCodeDirectoryProvider.future);
    } catch (_) {
      // Unreadable list: format check only.
    }
    if (!mounted || !(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    _continueAfterSave = continueAfter;

    if (_editing) {
      final ok = await _run(
        () => ref.read(sellerRepositoryProvider).updateDetails(_details()),
      );
      if (!ok || !mounted) return;
      ref.invalidate(sellerApplicationProvider);
      if (continueAfter) {
        Navigator.of(context).pop(true);
      } else {
        _leave(AppLocalizations.of(context).sellerSavedForLater);
      }
      return;
    }

    // New seller: prove the email first.
    final sent = await _run(
      () => ref
          .read(authRepositoryProvider)
          .requestEmailCode(_emailText, purpose: EmailCodePurpose.registration),
    );
    if (!sent || !mounted) return;

    setState(() {
      _verifying = true;
      _codeError = null;
      _code.clear();
    });
    _startResendTimer();
  }

  Future<void> _verifyCode() async {
    final l10n = AppLocalizations.of(context);

    if (_code.text.length != kEmailCodeLength) {
      setState(() => _codeError = l10n.codeRequired);
      return;
    }

    RegistrationEmailCheck? check;
    final ok = await _run(
      () async => check = await ref
          .read(authRepositoryProvider)
          .verifyRegistrationCode(email: _emailText, code: _code.text),
      onFailure: (message) => setState(() => _codeError = message),
    );
    final result = check;
    if (!ok || result == null || !mounted) return;

    if (result.status == RegistrationEmailStatus.accountExists) {
      return _showAccountExists();
    }

    final registered = await _run(
      () => ref
          .read(authRepositoryProvider)
          .registerSeller(
            details: _details(),
            email: _emailText,
            verificationToken: result.onboardingToken!,
          ),
    );
    if (!mounted) return;

    if (!registered) {
      // The code is used up: back to the form, where Save asks for a new one.
      return _showForm();
    }

    if (_continueAfterSave) {
      context.pushReplacement(AppRoutes.sellerVerification);
    } else {
      _leave(l10n.sellerSavedForLater);
    }
  }

  Future<void> _resendCode() async {
    final l10n = AppLocalizations.of(context);
    final sent = await _run(
      () => ref
          .read(authRepositoryProvider)
          .requestEmailCode(_emailText, purpose: EmailCodePurpose.registration),
    );
    if (!sent || !mounted) return;

    setState(() {
      _code.clear();
      _codeError = null;
    });
    _startResendTimer();
    showAuthSnackBar(context, l10n.codeResent);
  }

  Future<void> _showAccountExists() async {
    final l10n = AppLocalizations.of(context);

    final logIn = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        icon: const Icon(
          Icons.verified_user_outlined,
          color: SellerColors.purple,
          size: 32,
        ),
        title: Text(l10n.registerAccountExistsTitle),
        content: Text(l10n.sellerAccountExistsBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.registerUseAnotherEmail),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(backgroundColor: SellerColors.purple),
            child: Text(l10n.login),
          ),
        ],
      ),
    );
    if (!mounted) return;

    if (logIn == true) {
      // The code proved the email, so the server already opened the session.
      _leave(l10n.loginSuccess);
    } else {
      _showForm();
    }
  }

  void _showForm() {
    _resendTimer?.cancel();
    setState(() {
      _verifying = false;
      _codeError = null;
      _code.clear();
    });
  }

  void _leave(String message) {
    final messenger = ScaffoldMessenger.of(context);
    final user = ref.read(authRepositoryProvider).currentUser.value;
    context.go(AppRoutes.homeFor(user));
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary,
      ),
    );
  }

  Future<bool> _run(
    Future<void> Function() action, {
    void Function(String message)? onFailure,
  }) async {
    if (_isLoading) return false;
    final l10n = AppLocalizations.of(context);

    setState(() {
      _isLoading = true;
      _codeError = null;
    });

    try {
      await action();
      return true;
    } on AuthFailure catch (failure) {
      if (!mounted || failure.reason == AuthFailureReason.cancelled) {
        return false;
      }
      final message = authFailureMessage(l10n, failure);
      if (onFailure != null) {
        onFailure(message);
      } else {
        showAuthSnackBar(context, message);
      }
      return false;
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() => _resendRemaining = _resendSeconds);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return timer.cancel();
      setState(() => _resendRemaining--);
      if (_resendRemaining <= 0) timer.cancel();
    });
  }

  // =========================
  // Validators
  // =========================

  String? _required(String? value) => (value == null || value.trim().isEmpty)
      ? AppLocalizations.of(context).fieldRequired
      : null;

  String? _validateEmail(String? value) {
    final l10n = AppLocalizations.of(context);
    final text = value?.trim() ?? '';
    if (text.isEmpty) return l10n.emailRequired;
    if (!_emailPattern.hasMatch(text)) return l10n.emailInvalid;
    return null;
  }

  String? _validatePostalCode(String? value) {
    final l10n = AppLocalizations.of(context);
    final text = value?.trim() ?? '';
    if (text.isEmpty) return l10n.fieldRequired;
    if (!_country.isValidPostalCode(text)) return l10n.postalCodeInvalid;

    final directory = ref.read(postalCodeDirectoryProvider).value;
    if (directory != null && directory.covers(_country)) {
      if (!directory.contains(_country, text)) return l10n.postalCodeNotFound;
      if (!directory.matchesCity(_country, text, _address.city.text)) {
        return l10n.postalCodeCityMismatch;
      }
    }
    return null;
  }

  // =========================
  // UI
  // =========================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (_verifying) {
      return AuthPageScaffold(
        onBack: _showForm,
        canPop: false,
        onPopBlocked: _showForm,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: EmailVerificationStep(
            email: _emailText,
            codeController: _code,
            isLoading: _isLoading,
            errorText: _codeError,
            resendRemaining: _resendRemaining,
            onVerify: _verifyCode,
            onResend: _resendCode,
            onChangeEmail: _showForm,
          ),
        ),
      );
    }

    // Warm the postal code list up while the user types.
    ref.watch(postalCodeDirectoryProvider);

    return SellerScaffold(
      children: [
        SellerPageHeader(
          title: l10n.sellerRegTitle,
          subtitle: l10n.sellerRegSubtitle,
          image: SellerAssets.garageHeader,
        ),
        SellerStepper(
          labels: [l10n.sellerStepDetails, l10n.sellerStepVerification],
          current: 0,
        ),
        Form(
          key: _formKey,
          // An error goes as soon as its field is right.
          autovalidateMode: AutovalidateMode.onUserInteractionIfError,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [_businessInformation(l10n), _businessAddress(l10n)],
            ),
          ),
        ),
        _secureNotice(l10n),
        const SizedBox(height: 18),
        SellerPrimaryButton(
          text: l10n.sellerSaveContinue,
          trailingIcon: Icons.arrow_forward_rounded,
          isLoading: _isLoading && _continueAfterSave,
          onPressed: _isLoading ? null : () => _save(continueAfter: true),
        ),
        const SizedBox(height: 12),
        SellerOutlineButton(
          text: l10n.sellerFinishLater,
          onPressed: _isLoading ? null : () => _save(continueAfter: false),
        ),
      ],
    );
  }

  Widget _businessInformation(AppLocalizations l10n) {
    return SellerCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SellerSectionHeader(
            icon: Icons.store_mall_directory_outlined,
            title: l10n.sellerBusinessInfoTitle,
            subtitle: l10n.sellerBusinessInfoSubtitle,
          ),
          SellerFieldRow(
            left: SellerTextField(
              label: l10n.sellerBusinessName,
              required: true,
              icon: Icons.storefront_outlined,
              hint: l10n.sellerBusinessNameHint,
              controller: _businessName,
              enabled: !_isLoading,
              autofillHints: const [AutofillHints.organizationName],
              textCapitalization: TextCapitalization.words,
              validator: _required,
            ),
            right: SellerDropdownField<SellerBusinessType>(
              label: l10n.sellerBusinessType,
              required: true,
              icon: Icons.directions_car_outlined,
              value: _type,
              values: SellerBusinessType.values,
              labelOf: (type) => businessTypeLabel(l10n, type),
              enabled: !_isLoading,
              onChanged: (type) => setState(() => _type = type),
            ),
          ),
          SellerFieldRow(
            left: SellerTextField(
              label: l10n.sellerContactPerson,
              required: true,
              icon: Icons.person_outline_rounded,
              hint: l10n.fullNameHint,
              controller: _contact,
              enabled: !_isLoading,
              autofillHints: const [AutofillHints.name],
              textCapitalization: TextCapitalization.words,
              validator: _required,
            ),
            right: SellerTextField(
              label: l10n.sellerBusinessEmail,
              required: true,
              icon: Icons.mail_outline_rounded,
              hint: l10n.emailHint,
              controller: _email,
              enabled: !_isLoading,
              // The email is the login and can't change after sign-up.
              readOnly: _editing,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              validator: _validateEmail,
            ),
          ),
          ValueListenableBuilder(
            valueListenable: _phone.country,
            builder: (context, country, _) => SellerTextField(
              label: l10n.sellerBusinessPhone,
              required: true,
              icon: Icons.phone_outlined,
              hint: country.phoneExample,
              controller: _phone.number,
              prefix: PhoneCountryPrefix(
                controller: _phone,
                enabled: !_isLoading,
                highlight: SellerColors.purple,
              ),
              enabled: !_isLoading,
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumberNational],
              validator: (value) => _phone.validate(l10n, value),
            ),
          ),
        ],
      ),
    );
  }

  Widget _businessAddress(AppLocalizations l10n) {
    return SellerCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SellerSectionHeader(
            icon: Icons.location_on_outlined,
            title: l10n.sellerAddressTitle,
            subtitle: l10n.sellerAddressSubtitle,
          ),
          SellerFieldRow(
            left: SellerDropdownField<SupportedCountry>(
              label: l10n.sellerCountry,
              required: true,
              icon: Icons.language_rounded,
              value: _country,
              values: SupportedCountry.values,
              labelOf: (country) => countryName(l10n, country),
              enabled: !_isLoading,
              onChanged: (country) => setState(() {
                _address.country = country;
                // The calling code follows, unless one was picked.
                _phone.followCountry(country);
              }),
            ),
            right: SellerTextField(
              label: l10n.streetNumberLabel,
              required: true,
              icon: Icons.tag_rounded,
              hint: l10n.streetNumberHint,
              controller: _address.streetNumber,
              enabled: !_isLoading,
              keyboardType: TextInputType.streetAddress,
              textCapitalization: TextCapitalization.characters,
              validator: (value) => FormRules.validateStreetNumber(l10n, value),
            ),
          ),
          // Suggestions while typing fill the number, postal code and city.
          AddressAutocomplete(
            controller: _address.line1,
            streetNumber: _address.streetNumber,
            country: _country,
            enabled: !_isLoading,
            onSelected: (suggestion) =>
                setState(() => _address.applySuggestion(suggestion)),
            fieldBuilder: (context, focusNode) => SellerTextField(
              label: l10n.sellerStreet,
              required: true,
              icon: Icons.location_on_outlined,
              hint: l10n.addressLine1Hint,
              controller: _address.line1,
              focusNode: focusNode,
              enabled: !_isLoading,
              keyboardType: TextInputType.streetAddress,
              autofillHints: const [AutofillHints.streetAddressLine1],
              textCapitalization: TextCapitalization.words,
              validator: _required,
            ),
          ),
          const SizedBox(height: 14),
          SellerFieldRow(
            left: SellerTextField(
              label: l10n.sellerCity,
              required: true,
              icon: Icons.location_city_outlined,
              hint: l10n.cityHint,
              controller: _address.city,
              enabled: !_isLoading,
              autofillHints: const [AutofillHints.addressCity],
              textCapitalization: TextCapitalization.words,
              validator: _required,
            ),
            right: SellerTextField(
              label: l10n.sellerPostalCode,
              required: true,
              icon: Icons.markunread_outlined,
              hint: l10n.postalCodeHint,
              controller: _address.postalCode,
              enabled: !_isLoading,
              autofillHints: const [AutofillHints.postalCode],
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.done,
              validator: _validatePostalCode,
            ),
          ),
        ],
      ),
    );
  }

  Widget _secureNotice(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
      decoration: BoxDecoration(
        color: SellerColors.mint,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.verified_user_outlined,
            color: SellerColors.mintIcon,
            size: 40,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.sellerSecureTitle,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: SellerColors.title,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  l10n.sellerSecureBody,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.35,
                    color: SellerColors.text,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 44,
            height: 48,
            decoration: BoxDecoration(
              color: SellerColors.mintIcon.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.lock_rounded,
              color: SellerColors.mintIcon,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }
}
