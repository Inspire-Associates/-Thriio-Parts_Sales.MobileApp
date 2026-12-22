import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/utilities/price_formatter.dart';
import '../../../../../shared/widgets/buttons/app_primary_button.dart';
import '../../../../common/account/application/account_controller.dart';
import '../../../../common/auth/domain/entities/account_details.dart';
import '../../../../common/auth/domain/entities/auth_user.dart';
import '../../../../common/auth/domain/entities/workshop_registration.dart';
import '../../../../common/auth/domain/repositories/auth_repository.dart';
import '../../../../common/auth/presentation/providers/auth_repository_provider.dart';
import '../../../../common/auth/presentation/providers/current_user_provider.dart';
import '../../../../common/auth/presentation/widgets/auth_ui.dart';
import '../../../../common/auth/presentation/widgets/email_verification_step.dart';
import '../../../../common/legal/legal_screen.dart';
import '../../../../common/registration/presentation/providers/postal_code_provider.dart';
import '../../../../common/registration/domain/phone_number.dart';
import '../../../../common/registration/presentation/widgets/address_fields.dart';
import '../../../../common/registration/presentation/widgets/phone_country_prefix.dart';
import '../../../cart/application/cart_controller.dart';
import '../../../../marketplace/parts/application/known_parts_controller.dart';
import '../../../cart/presentation/screens/cart_screen.dart';
import '../../../orders/presentation/providers/orders_providers.dart';

enum _Step {
  /// Guest: email.
  email,

  /// Guest: 4-digit code.
  code,

  /// New personal buyer, or one without a saved address: name and
  /// addresses.
  details,

  /// Signed in: items, addresses and "Place order".
  review,
}

/// Checkout from the cart.
///
/// A guest only gives an email (proved by a code) and the delivery /
/// billing addresses: that creates a personal account and signs them in, so
/// their orders and addresses are there next time they log in. An email that
/// already has an account (a returning buyer or a registered workshop) is
/// signed in by the code. Workshops register beforehand.
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static const int _resendSeconds = 120;

  late _Step _step = ref.read(currentUserProvider) == null
      ? _Step.email
      : _Step.review;

  final _emailFormKey = GlobalKey<FormState>();
  final _detailsFormKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _fullName = TextEditingController();
  final _phone = PhoneNumberController();
  final _delivery = AddressFormControllers();
  final _billing = AddressFormControllers();

  bool _billingSame = true;
  bool _acceptedTerms = false;
  bool _isLoading = false;
  String? _codeError;

  /// Set once the code proves a new email: the account is created with it.
  String? _onboardingToken;

  Timer? _resendTimer;
  int _resendRemaining = 0;

  bool get _creatingAccount => _onboardingToken != null;

  @override
  void dispose() {
    _resendTimer?.cancel();
    _email.dispose();
    _code.dispose();
    _fullName.dispose();
    _phone.dispose();
    _delivery.dispose();
    _billing.dispose();
    super.dispose();
  }

  String get _emailText => _email.text.trim();

  // =========================
  // Actions
  // =========================

  void _back() {
    switch (_step) {
      case _Step.code:
        _resendTimer?.cancel();
        setState(() => _step = _Step.email);
      case _Step.details when _creatingAccount:
        // The code is used: start again from the email.
        setState(() {
          _onboardingToken = null;
          _step = _Step.email;
        });
      case _Step.details when _hasSavedAddress:
        setState(() => _step = _Step.review);
      case _:
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRoutes.cart);
        }
    }
  }

  bool get _hasSavedAddress =>
      ref.read(accountDetailsProvider).value?.deliveryAddress != null;

  Future<void> _sendCode() async {
    if (!(_emailFormKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    final sent = await _run(
      () => ref
          .read(authRepositoryProvider)
          .requestEmailCode(_emailText, purpose: EmailCodePurpose.checkout),
    );
    if (!sent || !mounted) return;

    setState(() {
      _step = _Step.code;
      _code.clear();
      _codeError = null;
    });
    _startResendTimer();
  }

  Future<void> _resendCode() async {
    final l10n = AppLocalizations.of(context);
    final sent = await _run(
      () => ref
          .read(authRepositoryProvider)
          .requestEmailCode(_emailText, purpose: EmailCodePurpose.checkout),
    );
    if (!sent || !mounted) return;

    setState(() {
      _code.clear();
      _codeError = null;
    });
    _startResendTimer();
    showAuthSnackBar(context, l10n.codeResent);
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
    _resendTimer?.cancel();

    if (result.status == RegistrationEmailStatus.accountExists) {
      // The code proved the email: the server signed the account in. Its
      // saved addresses and orders come back with it.
      showAuthSnackBar(context, l10n.checkoutWelcomeBack);
      return setState(() => _step = _Step.review);
    }

    setState(() {
      _onboardingToken = result.onboardingToken;
      _step = _Step.details;
    });
  }

  Future<void> _saveDetails() async {
    final l10n = AppLocalizations.of(context);
    try {
      await ref.read(postalCodeDirectoryProvider.future);
    } catch (_) {
      // Unreadable list: format check only.
    }
    if (!mounted || !(_detailsFormKey.currentState?.validate() ?? false)) {
      return;
    }
    FocusScope.of(context).unfocus();

    final delivery = _delivery.toAddress();
    final billing = _billingSame ? delivery : _billing.toAddress();
    final repository = ref.read(authRepositoryProvider);
    final token = _onboardingToken;

    final ok = await _run(
      () => token != null
          ? repository.registerPersonal(
              fullName: _fullName.text.trim(),
              email: _emailText,
              phone: _phone.e164,
              deliveryAddress: delivery,
              billingAddress: _billingSame ? null : billing,
              acceptedTerms: _acceptedTerms,
              verificationToken: token,
            )
          : repository.updateAddresses(
              deliveryAddress: delivery,
              billingAddress: billing,
            ),
    );
    if (!mounted) return;

    if (!ok) {
      // A used code can't create the account twice: ask for a new one.
      if (token != null) {
        setState(() {
          _onboardingToken = null;
          _step = _Step.email;
        });
      }
      return;
    }

    ref.invalidate(accountDetailsProvider);
    setState(() {
      _onboardingToken = null;
      _step = _Step.review;
    });
    if (token != null) showAuthSnackBar(context, l10n.checkoutAccountCreated);
  }

  void _editAddresses(AccountDetails account) {
    _fillAddress(_delivery, account.deliveryAddress);
    _fillAddress(_billing, account.billingAddress);
    _billingSame = _sameAddress(
      account.deliveryAddress,
      account.billingAddress,
    );
    setState(() => _step = _Step.details);
  }

  Future<void> _placeOrder(List<CartLine> lines) async {
    final l10n = AppLocalizations.of(context);
    final cart = {for (final line in lines) line.part.id: line.quantity};

    String? orderNumber;
    final ok = await _run(
      () async => orderNumber =
          (await ref.read(ordersRepositoryProvider).placeOrder(cart))
              .orderNumber,
    );
    if (!ok || !mounted) return;

    ref.read(cartProvider.notifier).clear();
    ref.invalidate(ordersProvider);

    final messenger = ScaffoldMessenger.of(context);
    context.go(AppRoutes.buyerOrders);
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.checkoutOrderPlaced(orderNumber ?? '')),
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

  static void _fillAddress(
    AddressFormControllers controllers,
    AddressDetails? address,
  ) {
    if (address == null) return;
    controllers.fill(address.toPostal());
  }

  static bool _sameAddress(AddressDetails? a, AddressDetails? b) =>
      a == null || b == null || a.singleLine == b.singleLine;

  // =========================
  // UI
  // =========================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider);
    final lines = cartLines(
      ref.watch(cartProvider),
      ref.watch(knownPartsProvider),
    );

    // Signed out (e.g. from another screen) while here: start from the email.
    final step =
        user == null &&
            (_step == _Step.review ||
                (_step == _Step.details && !_creatingAccount))
        ? _Step.email
        : _step;

    final Widget body;
    if (lines.isEmpty) {
      body = _Message(
        icon: Icons.shopping_cart_outlined,
        text: l10n.cartEmpty,
        action: l10n.cartBrowse,
        onAction: () => context.go(AppRoutes.buyerHome),
      );
    } else if (user?.role == 'SELLER') {
      body = _Message(
        icon: Icons.storefront_outlined,
        text: l10n.cartSellerNotAllowed,
      );
    } else {
      body = switch (step) {
        _Step.email => _emailStep(l10n),
        _Step.code => EmailVerificationStep(
          email: _emailText,
          codeController: _code,
          isLoading: _isLoading,
          errorText: _codeError,
          resendRemaining: _resendRemaining,
          onVerify: _verifyCode,
          onResend: _resendCode,
          onChangeEmail: _back,
        ),
        _Step.details => _detailsStep(l10n),
        _Step.review => _ReviewStep(
          user: user,
          lines: lines,
          isLoading: _isLoading,
          onEditAddresses: _editAddresses,
          onMissingAddress: () => setState(() => _step = _Step.details),
          onPlaceOrder: () => _placeOrder(lines),
        ),
      };
    }

    return PopScope(
      canPop: step == _Step.email || step == _Step.review,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(l10n.checkoutTitle),
          leading: BackButton(onPressed: _back),
        ),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                child: body,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _emailStep(AppLocalizations l10n) {
    return Form(
      key: _emailFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthTitle(text: l10n.checkoutEmailTitle, fontSize: 26),
          const SizedBox(height: AppSpacing.xs),
          AuthSubtitle(text: l10n.checkoutEmailSubtitle),
          const SizedBox(height: AppSpacing.lg),
          AuthTextField(
            icon: Icons.mail_outline_rounded,
            label: l10n.emailAddressLabel,
            hint: l10n.emailHint,
            controller: _email,
            enabled: !_isLoading,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) return l10n.emailRequired;
              if (!_emailPattern.hasMatch(text)) return l10n.emailInvalid;
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          AppPrimaryButton(
            text: l10n.checkoutContinue,
            icon: Icons.arrow_forward_rounded,
            width: double.infinity,
            isLoading: _isLoading,
            onPressed: _sendCode,
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.lavender,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.home_repair_service_outlined,
                      color: AppColors.darkPurple,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.checkoutWorkshopTitle,
                        style: AppTypography.cardHeading,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.checkoutWorkshopBody,
                  style: AppTypography.supporting,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    TextButton(
                      onPressed: _isLoading
                          ? null
                          : () => context.push(AppRoutes.login),
                      child: Text(l10n.login),
                    ),
                    TextButton(
                      onPressed: _isLoading
                          ? null
                          : () => context.push(AppRoutes.workshopRegister),
                      child: Text(l10n.drawerRegisterWorkshop),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailsStep(AppLocalizations l10n) {
    final postalCodes = ref.watch(postalCodeDirectoryProvider).value;
    const gap = SizedBox(height: AppSpacing.md);

    return Form(
      key: _detailsFormKey,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthTitle(text: l10n.checkoutAddressTitle, fontSize: 26),
            const SizedBox(height: AppSpacing.xs),
            AuthSubtitle(
              text: _creatingAccount
                  ? l10n.checkoutAddressSubtitleNew(_emailText)
                  : l10n.checkoutAddressSubtitle,
            ),
            const SizedBox(height: AppSpacing.lg),
            if (_creatingAccount) ...[
              AuthTextField(
                icon: Icons.person_outline_rounded,
                label: l10n.checkoutRecipient,
                hint: l10n.fullNameHint,
                controller: _fullName,
                enabled: !_isLoading,
                autofillHints: const [AutofillHints.name],
                textCapitalization: TextCapitalization.words,
                validator: (value) =>
                    (value?.trim() ?? '').isEmpty ? l10n.fieldRequired : null,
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
                  autofillHints: const [AutofillHints.telephoneNumberNational],
                  validator: (value) => _phone.validate(l10n, value),
                ),
              ),
              gap,
            ],
            _SectionLabel(
              icon: Icons.local_shipping_outlined,
              text: l10n.checkoutDeliveryAddress,
            ),
            AddressFields(
              controllers: _delivery,
              postalCodes: postalCodes,
              enabled: !_isLoading,
              onCountryChanged: (country) => setState(() {
                _delivery.country = country;
                _phone.followCountry(country);
              }),
              onSuggestionPicked: () => setState(() {}),
            ),
            gap,
            CheckboxListTile(
              value: _billingSame,
              onChanged: _isLoading
                  ? null
                  : (value) => setState(() => _billingSame = value ?? true),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              activeColor: AppColors.darkTeal,
              title: Text(l10n.checkoutBillingSame),
            ),
            if (!_billingSame) ...[
              gap,
              _SectionLabel(
                icon: Icons.receipt_long_outlined,
                text: l10n.checkoutBillingAddress,
              ),
              AddressFields(
                controllers: _billing,
                postalCodes: postalCodes,
                enabled: !_isLoading,
                onCountryChanged: (country) =>
                    setState(() => _billing.country = country),
              ),
            ],
            if (_creatingAccount) ...[
              gap,
              FormField<bool>(
                validator: (_) => _acceptedTerms ? null : l10n.termsRequired,
                builder: (field) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CheckboxListTile(
                      value: _acceptedTerms,
                      onChanged: _isLoading
                          ? null
                          : (value) {
                              setState(() => _acceptedTerms = value ?? false);
                              field.didChange(value);
                            },
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                      activeColor: AppColors.darkTeal,
                      title: Text(
                        l10n.termsAgreement,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                          height: 1.35,
                        ),
                      ),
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
                ),
              ),
              const LegalLinks(),
            ],
            const SizedBox(height: AppSpacing.lg),
            AppPrimaryButton(
              text: l10n.checkoutSaveAddress,
              icon: Icons.arrow_forward_rounded,
              width: double.infinity,
              isLoading: _isLoading,
              onPressed: _saveDetails,
            ),
          ],
        ),
      ),
    );
  }
}

/// Signed in: what is ordered, where it goes, and "Place order".
class _ReviewStep extends ConsumerWidget {
  const _ReviewStep({
    required this.user,
    required this.lines,
    required this.isLoading,
    required this.onEditAddresses,
    required this.onMissingAddress,
    required this.onPlaceOrder,
  });

  final AuthUser? user;
  final List<CartLine> lines;
  final bool isLoading;
  final ValueChanged<AccountDetails> onEditAddresses;
  final VoidCallback onMissingAddress;
  final VoidCallback onPlaceOrder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final account = ref.watch(accountDetailsProvider);

    String price(int cents) =>
        PriceFormatter.format(priceInCents: cents, languageCode: language);

    return switch (account) {
      AsyncData(:final value) => _content(context, l10n, value, price),
      AsyncError() => _Message(
        icon: Icons.cloud_off_rounded,
        text: l10n.authNetworkError,
        action: l10n.sellerRetry,
        onAction: () => ref.invalidate(accountDetailsProvider),
      ),
      _ => const Padding(
        padding: EdgeInsets.all(48),
        child: Center(child: CircularProgressIndicator()),
      ),
    };
  }

  Widget _content(
    BuildContext context,
    AppLocalizations l10n,
    AccountDetails account,
    String Function(int cents) price,
  ) {
    final delivery = account.deliveryAddress;
    final billing = account.billingAddress;
    final isWorkshop = account.workshop != null;

    if (delivery == null) {
      // A personal account from before checkout saved addresses.
      WidgetsBinding.instance.addPostFrameCallback((_) => onMissingAddress());
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.checkoutSignedInAs(
            account.workshop?.name ?? account.fullName,
            account.email,
          ),
          style: AppTypography.supporting,
        ),
        const SizedBox(height: 14),
        _Card(
          title: l10n.checkoutItems,
          children: [
            for (final line in lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    PartThumbnail(part: line.part, size: 48),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${line.quantity} × ${line.part.name}',
                        style: AppTypography.body,
                      ),
                    ),
                    Text(
                      price(line.part.priceInCents * line.quantity),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            const Divider(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.checkoutTotal,
                    style: AppTypography.cardHeading,
                  ),
                ),
                Text(
                  price(cartTotalCents(lines)),
                  style: AppTypography.cardHeading,
                ),
              ],
            ),
          ],
        ),
        _Card(
          title: l10n.checkoutDeliveryAddress,
          trailing: isWorkshop
              ? null
              : TextButton(
                  onPressed: isLoading ? null : () => onEditAddresses(account),
                  child: Text(l10n.checkoutChange),
                ),
          children: [
            Text(delivery.singleLine, style: AppTypography.body),
            const SizedBox(height: 12),
            Text(l10n.checkoutBillingAddress, style: AppTypography.cardHeading),
            const SizedBox(height: 4),
            Text((billing ?? delivery).singleLine, style: AppTypography.body),
            if (isWorkshop) ...[
              const SizedBox(height: 10),
              Text(
                l10n.checkoutWorkshopAddressHint,
                style: AppTypography.supporting,
              ),
            ],
          ],
        ),
        Text(l10n.cartPaymentLater, style: AppTypography.supporting),
        const SizedBox(height: 18),
        AppPrimaryButton(
          text: l10n.checkoutPlaceOrder,
          icon: Icons.check_circle_outline_rounded,
          width: double.infinity,
          isLoading: isLoading,
          onPressed: onPlaceOrder,
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.children, this.trailing});

  final String title;
  final List<Widget> children;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: AppTypography.cardHeading),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 6),
          ...children,
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, color: AppColors.darkTeal),
          const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(text, style: AppTypography.cardHeading),
            ),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.text,
    this.action,
    this.onAction,
  });

  final IconData icon;
  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(icon, size: 56, color: AppColors.secondary),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: AppTypography.cardHeading,
          ),
          if (action != null) ...[
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onAction, child: Text(action!)),
          ],
        ],
      ),
    );
  }
}
