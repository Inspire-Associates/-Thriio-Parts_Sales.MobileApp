import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../core/utils/form_validators.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/widgets/branding/app_logo.dart';
import '../../../../../shared/widgets/buttons/app_primary_button.dart';
import '../../../../../shared/widgets/forms/field_pair.dart';
import '../../../auth/domain/entities/workshop_registration.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../auth/presentation/providers/auth_repository_provider.dart';
import '../../../auth/presentation/widgets/auth_ui.dart';
import '../../../auth/presentation/widgets/email_verification_step.dart';
import '../../../auth/presentation/widgets/login_parts_hero.dart';
import '../../../legal/legal_screen.dart';
import '../../data/postal_code_directory.dart';
import '../providers/postal_code_provider.dart';
import '../../domain/phone_number.dart';
import '../widgets/address_fields.dart';
import '../widgets/authorized_id_upload.dart';
import '../widgets/phone_country_prefix.dart';

/// Steps in order. The email is verified right after step 1, before any
/// business details are typed.
enum _RegisterStep { account, verify, workshop, address }

/// Workshop (professional buyer) sign-up, passwordless:
///
/// 1. Account: Google / Apple or full name, email, phone (optional).
/// 2. Verify: 4-digit email code (skipped when Google / Apple already
///    verified the email). An email that already has an account is offered
///    a login instead.
/// 3. Workshop: country, workshop name, SIRET / company number, VAT and
///    the authorized person's ID (file upload, required).
/// 4. Addresses: billing, delivery, terms -> Create Account, signed in.
///
/// One email = one Thriio account, enforced by the server.
class WorkshopRegisterScreen extends ConsumerStatefulWidget {
  const WorkshopRegisterScreen({super.key});

  @override
  ConsumerState<WorkshopRegisterScreen> createState() =>
      _WorkshopRegisterScreenState();
}

class _WorkshopRegisterScreenState
    extends ConsumerState<WorkshopRegisterScreen> {
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static const int _resendSeconds = 120; // 2 minutes

  // One form per form step, so "Next" only checks the fields on screen.
  final _formKeys = {
    for (final step in [
      _RegisterStep.account,
      _RegisterStep.workshop,
      _RegisterStep.address,
    ])
      step: GlobalKey<FormState>(),
  };
  final _scrollController = ScrollController();

  final _workshopName = TextEditingController();
  final _companyNumber = TextEditingController();
  final _vatNumber = TextEditingController();
  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _phone = PhoneNumberController();
  final _billing = AddressFormControllers();
  final _delivery = AddressFormControllers();
  final _codeController = TextEditingController();

  _RegisterStep _step = _RegisterStep.account;
  SupportedCountry _businessCountry = SupportedCountry.fr;
  bool _deliverySameAsBilling = true;
  bool _acceptedTerms = false;
  bool _isLoading = false;
  String? _codeError;

  /// Set when Google / Apple filled the email (already verified).
  String? _socialIdToken;

  /// The email proven by the code (or Google / Apple) and its token.
  /// Editing the email on step 1 afterwards asks for a new code.
  String? _verifiedEmail;
  String? _verificationToken;

  /// The authorized person's ID, uploaded for [_verifiedEmail].
  UploadedAuthorizedId? _authorizedId;
  bool _uploadingId = false;

  /// Why the last [_run] failed, for its onFailure.
  AuthFailureReason? _lastFailure;

  Timer? _resendTimer;
  int _resendRemaining = 0;

  @override
  void dispose() {
    _resendTimer?.cancel();
    _scrollController.dispose();
    for (final controller in [
      _workshopName,
      _companyNumber,
      _vatNumber,
      _fullName,
      _email,
      _codeController,
    ]) {
      controller.dispose();
    }
    _phone.dispose();
    _billing.dispose();
    _delivery.dispose();
    super.dispose();
  }

  String get _emailText => _email.text.trim();

  bool get _isFrance => _businessCountry == SupportedCountry.fr;

  bool get _emailIsVerified =>
      _verifiedEmail != null &&
      _verifiedEmail!.toLowerCase() == _emailText.toLowerCase();

  // =========================
  // Navigation
  // =========================

  void _goToStep(_RegisterStep step) {
    if (step != _RegisterStep.verify) _resendTimer?.cancel();

    setState(() {
      _step = step;
      _codeError = null;
      if (step != _RegisterStep.verify) _codeController.clear();
    });

    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  /// Back: previous step, or leave the screen from step 1.
  void _goBack() {
    switch (_step) {
      case _RegisterStep.account:
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRoutes.buyerHome);
        }
      case _RegisterStep.verify:
      case _RegisterStep.workshop:
        _goToStep(_RegisterStep.account);
      case _RegisterStep.address:
        _goToStep(_RegisterStep.workshop);
    }
  }

  Future<void> _next() async {
    if (_step == _RegisterStep.address) {
      // Postal codes are checked against the CSV files: wait for them.
      try {
        await ref.read(postalCodeDirectoryProvider.future);
      } catch (_) {
        // Files unreadable: format check only.
      }
      if (!mounted) return;
    }

    if (!(_formKeys[_step]?.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();

    switch (_step) {
      case _RegisterStep.account:
        if (_emailIsVerified) {
          _goToStep(_RegisterStep.workshop);
        } else {
          await _sendRegistrationCode();
        }
      case _RegisterStep.workshop:
        _goToStep(_RegisterStep.address);
      case _RegisterStep.address:
        await _submit();
      case _RegisterStep.verify:
        break;
    }
  }

  /// Leaves the screen signed in, with [message].
  void _leaveSignedIn(String message) {
    final messenger = ScaffoldMessenger.of(context);

    if (context.canPop()) {
      context.pop(true);
    } else {
      context.go(AppRoutes.buyerHome);
    }

    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary,
      ),
    );
  }

  /// The verified email already has an account: log in or change email.
  Future<void> _showAccountExists() async {
    final l10n = AppLocalizations.of(context);

    final logIn = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        icon: const Icon(
          Icons.verified_user_outlined,
          color: AppColors.darkTeal,
          size: 32,
        ),
        title: Text(
          l10n.registerAccountExistsTitle,
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          l10n.registerAccountExistsBody,
          style: const TextStyle(color: AppColors.textSecondary, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.registerUseAnotherEmail),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            child: Text(l10n.login),
          ),
        ],
      ),
    );

    if (!mounted) return;

    if (logIn == true) {
      // The code proved the email, so the server already opened the session.
      _leaveSignedIn(l10n.loginSuccess);
    } else {
      _verifiedEmail = null;
      _verificationToken = null;
      _authorizedId = null;
      _goToStep(_RegisterStep.account);
    }
  }

  // =========================
  // Actions
  // =========================

  Future<void> _fillFromSocial(
    String provider,
    Future<SocialProfile> Function(AuthRepository repository) fetch,
  ) async {
    final l10n = AppLocalizations.of(context);
    SocialProfile? profile;

    await _run(
      () async => profile = await fetch(ref.read(authRepositoryProvider)),
      notAvailableMessage: l10n.socialComingSoon(provider),
    );

    final filled = profile;
    if (filled == null || !mounted) return;

    setState(() {
      _fullName.text = filled.fullName;
      _email.text = filled.email;
      _socialIdToken = filled.idToken;
      // Google / Apple already verified this email: no code needed.
      _verifiedEmail = filled.email;
      _verificationToken = filled.idToken;
      // An ID uploaded for another email can't be used.
      _authorizedId = null;
    });

    showAuthSnackBar(context, l10n.socialFilled(provider));
  }

  Future<void> _sendRegistrationCode() async {
    final sent = await _run(
      () => ref
          .read(authRepositoryProvider)
          .requestEmailCode(_emailText, purpose: EmailCodePurpose.registration),
    );

    if (!sent || !mounted) return;

    _goToStep(_RegisterStep.verify);
    _startResendTimer();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final token = _verificationToken;

    // Not reachable without a verified email; send back to be safe.
    if (token == null || !_emailIsVerified) {
      _goToStep(_RegisterStep.account);
      return;
    }

    // Checked on the workshop step; send back there if it is gone.
    final authorizedId = _authorizedId;
    if (authorizedId == null) {
      _goToStep(_RegisterStep.workshop);
      return;
    }

    final billing = _billing.toAddress();

    final data = WorkshopRegistration(
      workshopName: _workshopName.text.trim(),
      companyNumber: _companyNumber.text.replaceAll(' ', ''),
      vatNumber: FormRules.normalizeVat(_vatNumber.text),
      fullName: _fullName.text.trim(),
      email: _emailText,
      phone: _phone.e164,
      billingAddress: billing,
      deliveryAddress: _deliverySameAsBilling ? billing : _delivery.toAddress(),
      acceptedTerms: _acceptedTerms,
      verificationToken: token,
      authorizedIdToken: authorizedId.token,
    );

    final ok = await _run(
      () => ref.read(authRepositoryProvider).registerWorkshop(data),
      onFailure: (message) {
        showAuthSnackBar(context, message);
        // The upload expired (1 hour): upload it again.
        if (_lastFailure == AuthFailureReason.authorizedIdRequired) {
          setState(() => _authorizedId = null);
          _goToStep(_RegisterStep.workshop);
        }
      },
    );

    // Account created and signed in: no second login.
    if (ok && mounted) _leaveSignedIn(l10n.registerSuccess);
  }

  Future<void> _uploadAuthorizedId(FormFieldState<void> field) async {
    final token = _verificationToken;
    if (token == null || _isLoading) return;

    final picked = await pickDocument(context, ref);
    if (picked == null || !mounted) return;

    setState(() => _uploadingId = true);
    UploadedAuthorizedId? uploaded;
    await _run(
      () async => uploaded = await ref
          .read(authRepositoryProvider)
          .uploadRegistrationAuthorizedId(
            verificationToken: token,
            bytes: picked.bytes,
            fileName: picked.fileName,
          ),
    );
    if (!mounted) return;

    setState(() {
      _uploadingId = false;
      if (uploaded != null) _authorizedId = uploaded;
    });
    if (uploaded != null) field.validate();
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
      _codeController.clear();
      _codeError = null;
    });

    _startResendTimer();

    showAuthSnackBar(context, l10n.codeResent);
  }

  Future<void> _verifyCode() async {
    final l10n = AppLocalizations.of(context);
    final code = _codeController.text;

    if (code.length != kEmailCodeLength) {
      setState(() => _codeError = l10n.codeRequired);
      return;
    }

    RegistrationEmailCheck? check;

    final ok = await _run(
      () async => check = await ref
          .read(authRepositoryProvider)
          .verifyRegistrationCode(email: _emailText, code: code),
      onFailure: (message) => setState(() => _codeError = message),
    );

    final result = check;
    if (!ok || result == null || !mounted) return;

    switch (result.status) {
      case RegistrationEmailStatus.accountExists:
        await _showAccountExists();
      case RegistrationEmailStatus.available:
      case RegistrationEmailStatus.resumable:
        _verifiedEmail = _emailText;
        _verificationToken = result.onboardingToken;
        _authorizedId = null;
        _goToStep(_RegisterStep.workshop);
        showAuthSnackBar(context, l10n.registerEmailVerified);
    }
  }

  /// Runs [action] with the loading state on. Returns true on success.
  Future<bool> _run(
    Future<void> Function() action, {
    void Function(String message)? onFailure,
    String? notAvailableMessage,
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
      // Closing the Google / Apple sheet is not an error.
      if (!mounted || failure.reason == AuthFailureReason.cancelled) {
        return false;
      }
      _lastFailure = failure.reason;

      final message = authFailureMessage(
        l10n,
        failure,
        notAvailableMessage: notAvailableMessage,
      );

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

  String? _required(String? value) {
    final l10n = AppLocalizations.of(context);
    return (value == null || value.trim().isEmpty) ? l10n.fieldRequired : null;
  }

  String? _validateCompanyNumber(String? value) {
    final l10n = AppLocalizations.of(context);
    final text = (value ?? '').replaceAll(' ', '');

    if (text.isEmpty) return l10n.fieldRequired;

    if (_isFrance && !RegExp(r'^\d{14}$').hasMatch(text)) {
      return l10n.siretInvalid;
    }

    return null;
  }

  String? _validateEmail(String? value) {
    final l10n = AppLocalizations.of(context);
    final text = value?.trim() ?? '';

    if (text.isEmpty) return l10n.emailRequired;
    if (!_emailPattern.hasMatch(text)) return l10n.emailInvalid;
    return null;
  }

  /// Required, 8-15 digits.
  String? _validatePhone(String? value) =>
      _phone.validate(AppLocalizations.of(context), value);

  // =========================
  // UI
  // =========================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return AuthPageScaffold(
      onBack: _goBack,
      scrollController: _scrollController,
      // Android back moves one step back instead of leaving.
      canPop: _step == _RegisterStep.account,
      onPopBlocked: _goBack,
      child: AnimatedSwitcher(
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 220),
        child: _step == _RegisterStep.verify
            ? Padding(
                key: const ValueKey(_RegisterStep.verify),
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildProgress(l10n),
                    const SizedBox(height: AppSpacing.md),
                    EmailVerificationStep(
                      email: _emailText,
                      codeController: _codeController,
                      isLoading: _isLoading,
                      errorText: _codeError,
                      resendRemaining: _resendRemaining,
                      onVerify: _verifyCode,
                      onResend: _resendCode,
                      onChangeEmail: () => _goToStep(_RegisterStep.account),
                    ),
                  ],
                ),
              )
            : _buildFormStep(l10n),
      ),
    );
  }

  Widget _buildProgress(AppLocalizations l10n) {
    return _StepProgress(
      current: _step.index,
      labels: [
        l10n.registerStepAccount,
        l10n.registerStepVerify,
        l10n.registerStepWorkshop,
        l10n.registerStepAddress,
      ],
    );
  }

  Widget _buildFormStep(AppLocalizations l10n) {
    final (String title, String? subtitle, Widget fields) = switch (_step) {
      _RegisterStep.account => (
        l10n.registerStepAccountTitle,
        null,
        _buildAccountFields(l10n),
      ),
      _RegisterStep.workshop => (
        l10n.registerStepWorkshopTitle,
        l10n.registerStepWorkshopSubtitle,
        _buildWorkshopFields(l10n),
      ),
      _ => (
        l10n.registerStepAddressTitle,
        l10n.registerStepAddressSubtitle,
        _buildAddressFields(l10n),
      ),
    };

    final isFirst = _step == _RegisterStep.account;
    final isLast = _step == _RegisterStep.address;

    return Column(
      key: ValueKey(_step),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(child: AppLogo(width: 160)),

        const SizedBox(height: AppSpacing.sm + 4),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: AuthTitle(text: l10n.registerWorkshopTitle, fontSize: 27),
        ),

        if (isFirst) ...[
          const SizedBox(height: AppSpacing.xs),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: AuthSubtitle(text: l10n.registerWorkshopSubtitle),
          ),
          const SizedBox(height: AppSpacing.md),
          const LoginPartsHero(),
        ],

        const SizedBox(height: AppSpacing.md + 4),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildProgress(l10n),

              const SizedBox(height: AppSpacing.lg),

              Semantics(
                header: true,
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Manrope',
                    color: AppColors.primary,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),

              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ],

              const SizedBox(height: AppSpacing.md + 4),

              Form(
                key: _formKeys[_step],
                child: AutofillGroup(child: fields),
              ),

              const SizedBox(height: AppSpacing.lg),

              // =========================
              // Back / Next (Create Account on the last step)
              // =========================
              Row(
                children: [
                  if (!isFirst) ...[
                    SizedBox(
                      height: 52,
                      child: OutlinedButton.icon(
                        onPressed: _isLoading ? null : _goBack,
                        icon: const Icon(Icons.arrow_back_rounded, size: 20),
                        label: Text(l10n.registerPrevious),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(
                            color: AppColors.border,
                            width: 1.4,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          textStyle: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm + 4),
                  ],
                  Expanded(
                    child: AppPrimaryButton(
                      text: isLast
                          ? l10n.registerCreateAccount
                          : l10n.registerNext,
                      icon: isLast
                          ? Icons.person_add_alt_1_rounded
                          : Icons.arrow_forward_rounded,
                      width: double.infinity,
                      height: 52,
                      isLoading: _isLoading,
                      onPressed: _next,
                    ),
                  ),
                ],
              ),

              if (isFirst) ...[
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      l10n.registerHaveAccount,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                    TextButton(
                      onPressed: _isLoading
                          ? null
                          : () => context.pushReplacement(AppRoutes.login),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.darkPurple,
                        minimumSize: const Size(48, 44),
                        textStyle: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      child: Text(l10n.login),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // =========================
  // Step 1: Account
  // =========================
  Widget _buildAccountFields(AppLocalizations l10n) {
    const gap = SizedBox(height: AppSpacing.md);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthOrDivider(text: l10n.registerQuickSignUp),

        const SizedBox(height: 12),

        AuthSocialButtons(
          onGoogle: _isLoading
              ? null
              : () => _fillFromSocial('Google', (r) => r.fetchGoogleProfile()),
          onApple: _isLoading
              ? null
              : () => _fillFromSocial('Apple', (r) => r.fetchAppleProfile()),
        ),

        const SizedBox(height: 20),

        AuthOrDivider(text: l10n.registerOrFillDetails),

        const SizedBox(height: 20),

        AuthTextField(
          icon: Icons.person_outline_rounded,
          label: l10n.fullNameLabel,
          hint: l10n.fullNameHint,
          controller: _fullName,
          enabled: !_isLoading,
          autofillHints: const [AutofillHints.name],
          textCapitalization: TextCapitalization.words,
          validator: _required,
        ),

        gap,

        AuthTextField(
          icon: Icons.mail_outline_rounded,
          label: l10n.emailAddressLabel,
          hint: l10n.emailHint,
          controller: _email,
          enabled: !_isLoading,
          readOnly: _socialIdToken != null,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          helperText: l10n.registerEmailHelp,
          validator: _validateEmail,
        ),

        gap,

        ValueListenableBuilder(
          valueListenable: _phone.country,
          builder: (context, country, _) => AuthTextField(
            icon: Icons.phone_outlined,
            label: l10n.phoneLabel,
            hint: country.phoneExample,
            controller: _phone.number,
            prefix: PhoneCountryPrefix(
              controller: _phone,
              enabled: !_isLoading,
            ),
            enabled: !_isLoading,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.telephoneNumberNational],
            validator: _validatePhone,
            onFieldSubmitted: (_) => _next(),
          ),
        ),
      ],
    );
  }

  // =========================
  // Step 2: Workshop
  // =========================
  Widget _buildWorkshopFields(AppLocalizations l10n) {
    const gap = SizedBox(height: AppSpacing.md);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CountryField(
          value: _businessCountry,
          enabled: !_isLoading,
          onChanged: (country) => setState(() {
            // The billing address starts in the same country.
            if (_billing.country == _businessCountry) {
              _billing.country = country;
            }
            _businessCountry = country;
            _phone.followCountry(country);
          }),
        ),

        gap,

        AuthTextField(
          icon: Icons.storefront_outlined,
          label: l10n.workshopNameLabel,
          hint: l10n.workshopNameHint,
          controller: _workshopName,
          enabled: !_isLoading,
          autofillHints: const [AutofillHints.organizationName],
          textCapitalization: TextCapitalization.words,
          validator: _required,
        ),

        gap,

        // Side by side, input boxes on one line even if a label wraps.
        FieldPair(
          spacing: AppSpacing.sm + 4,
          stackedSpacing: AppSpacing.md,
          minRowWidth: 330,
          maxTextScale: 1.3,
          left: AuthTextField(
            icon: Icons.badge_outlined,
            label: _isFrance ? l10n.siretLabel : l10n.companyNumberLabel,
            hint: _isFrance ? l10n.siretHint : l10n.companyNumberHint,
            controller: _companyNumber,
            enabled: !_isLoading,
            keyboardType: _isFrance ? TextInputType.number : TextInputType.text,
            validator: _validateCompanyNumber,
          ),
          right: AuthTextField(
            icon: Icons.receipt_long_outlined,
            label: l10n.vatLabel,
            hint: l10n.vatHint,
            controller: _vatNumber,
            enabled: !_isLoading,
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.characters,
            validator: (value) =>
                FormRules.validateVat(AppLocalizations.of(context), value),
          ),
        ),

        const SizedBox(height: AppSpacing.lg),

        FormField<void>(
          validator: (_) =>
              _authorizedId == null ? l10n.authorizedIdMissing : null,
          builder: (field) => AuthorizedIdUploadTile(
            document: _authorizedId?.document,
            busy: _uploadingId,
            enabled: !_isLoading,
            errorText: field.errorText,
            onPick: () => _uploadAuthorizedId(field),
          ),
        ),
      ],
    );
  }

  // =========================
  // Step 3: Addresses + terms
  // =========================
  Widget _buildAddressFields(AppLocalizations l10n) {
    final PostalCodeDirectory? postalCodes = ref
        .watch(postalCodeDirectoryProvider)
        .value;
    const gap = SizedBox(height: AppSpacing.md);
    const sectionGap = SizedBox(height: AppSpacing.lg + 4);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthSectionHeader(
          icon: Icons.receipt_outlined,
          text: l10n.registerSectionBilling,
        ),

        gap,

        AddressFields(
          controllers: _billing,
          postalCodes: postalCodes,
          enabled: !_isLoading,
          onCountryChanged: (country) =>
              setState(() => _billing.country = country),
        ),

        sectionGap,

        AuthSectionHeader(
          icon: Icons.local_shipping_outlined,
          text: l10n.registerSectionDelivery,
        ),

        const SizedBox(height: AppSpacing.sm),

        _CheckRow(
          value: _deliverySameAsBilling,
          label: Text(
            l10n.deliverySameAsBilling,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          onChanged: _isLoading
              ? null
              : (value) => setState(() => _deliverySameAsBilling = value),
        ),

        if (!_deliverySameAsBilling) ...[
          gap,
          AddressFields(
            controllers: _delivery,
            postalCodes: postalCodes,
            enabled: !_isLoading,
            onCountryChanged: (country) =>
                setState(() => _delivery.country = country),
          ),
        ],

        sectionGap,

        FormField<bool>(
          initialValue: _acceptedTerms,
          validator: (_) => _acceptedTerms ? null : l10n.termsRequired,
          builder: (field) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CheckRow(
                  value: _acceptedTerms,
                  hasError: field.hasError,
                  label: Text(
                    l10n.termsAgreement,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      height: 1.35,
                    ),
                  ),
                  onChanged: _isLoading
                      ? null
                      : (value) {
                          setState(() => _acceptedTerms = value);
                          field.didChange(value);
                        },
                ),
                if (field.hasError)
                  Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Text(
                      field.errorText!,
                      style: const TextStyle(
                        color: AppColors.error,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),

        const LegalLinks(),
      ],
    );
  }
}

// =========================
// Step progress: one bar per step, with labels
// =========================

class _StepProgress extends StatelessWidget {
  const _StepProgress({required this.current, required this.labels});

  /// Zero-based index of the current step.
  final int current;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final total = labels.length;

    return Semantics(
      label: l10n.registerStepOf(current + 1, total),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.registerStepOf(current + 1, total),
              style: const TextStyle(
                color: AppColors.darkPurple,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < total; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          height: 6,
                          decoration: BoxDecoration(
                            color: i <= current
                                ? AppColors.darkTeal
                                : AppColors.lavender,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            if (i < current) ...[
                              const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.darkTeal,
                                size: 14,
                              ),
                              const SizedBox(width: 3),
                            ],
                            Flexible(
                              child: Text(
                                labels[i],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: i <= current
                                      ? AppColors.primary
                                      : AppColors.textSecondary,
                                  fontSize: 12,
                                  fontWeight: i == current
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Whole row is tappable; 48px touch target.
class _CheckRow extends StatelessWidget {
  const _CheckRow({
    required this.value,
    required this.label,
    required this.onChanged,
    this.hasError = false,
  });

  final bool value;
  final Widget label;
  final ValueChanged<bool>? onChanged;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: InkWell(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              Checkbox(
                value: value,
                onChanged: onChanged == null
                    ? null
                    : (checked) => onChanged!(checked ?? false),
                activeColor: AppColors.darkTeal,
                side: BorderSide(
                  color: hasError ? AppColors.error : AppColors.secondary,
                  width: 1.6,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(child: label),
            ],
          ),
        ),
      ),
    );
  }
}
