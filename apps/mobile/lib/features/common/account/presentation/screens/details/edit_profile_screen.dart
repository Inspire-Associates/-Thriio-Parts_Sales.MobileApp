import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../../core/theme/app_colors.dart';
import '../../../../registration/domain/phone_number.dart';
import '../../../../registration/presentation/widgets/phone_country_prefix.dart';
import '../../../../../../l10n/app_localizations.dart';
import '../../../../../../shared/widgets/buttons/app_primary_button.dart';
import '../../../application/account_controller.dart';
import '../../../application/profile_change_watcher.dart';
import '../../../../auth/domain/entities/account_details.dart';
import '../../../../auth/domain/repositories/auth_repository.dart';
import '../../../../auth/presentation/providers/auth_repository_provider.dart';
import '../../../../auth/presentation/providers/current_user_provider.dart';
import '../../../../auth/presentation/widgets/auth_ui.dart';
import '../../widgets/editable_photo.dart';
import 'account_detail_scaffold.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key, this.title, this.showPhoto = false});

  /// Defaults to "Edit profile". Workshops open this as
  /// "Representative details".
  final String? title;

  /// The profile photo above the form: sellers and personal accounts.
  /// Workshops change their logo on "Manage profile" instead.
  final bool showPhoto;

  @override
  Widget build(BuildContext context) {
    return AccountDetailsLoader(
      title: title ?? AppLocalizations.of(context).accountEditProfile,
      builder: (details) => [
        if (showPhoto) const _ProfilePhoto(),
        _ProfileForm(
          // Starts over with the new details once an admin approves them.
          key: ValueKey((details.fullName, details.phone)),
          details: details,
        ),
      ],
    );
  }
}

class _ProfilePhoto extends ConsumerWidget {
  const _ProfilePhoto();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Center(
        child: EditablePhoto(kind: AccountImage.avatar, user: user, size: 96),
      ),
    );
  }
}

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({super.key, required this.details});

  final AccountDetails details;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.details.fullName);
  late final _phone = PhoneNumberController(initial: widget.details.phone);

  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !(_formKey.currentState?.validate() ?? false)) return;

    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final phone = _phone.e164;

    setState(() => _saving = true);

    try {
      final applied = await ref
          .read(authRepositoryProvider)
          .updateProfile(
            fullName: _name.text.trim(),
            phone: phone.isEmpty ? null : phone,
          );
      ref.invalidate(accountDetailsProvider);
      // Starts waiting for the admin's answer.
      if (!applied) {
        unawaited(ref.read(profileChangeWatcherProvider.notifier).check());
      }

      messenger.showSnackBar(
        SnackBar(
          content: Text(
            applied
                ? l10n.accountProfileSaved
                : l10n.accountProfileSentForApproval,
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primary,
        ),
      );
      if (mounted) navigator.pop();
    } on AuthFailure catch (failure) {
      if (mounted) {
        showAuthSnackBar(context, authFailureMessage(l10n, failure));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    InputDecoration field(String label, IconData icon) => InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: AppColors.darkTeal),
    );

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.details.pendingChange != null) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.hourglass_top_rounded,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(l10n.accountProfilePending)),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          TextFormField(
            controller: _name,
            enabled: !_saving,
            textCapitalization: TextCapitalization.words,
            autofillHints: const [AutofillHints.name],
            maxLength: 160,
            decoration: field(
              l10n.fullNameLabel,
              Icons.person_outline_rounded,
            ).copyWith(counterText: ''),
            validator: (value) =>
                (value?.trim() ?? '').isEmpty ? l10n.accountNameRequired : null,
          ),
          const SizedBox(height: 16),
          ValueListenableBuilder(
            valueListenable: _phone.country,
            builder: (context, country, _) => TextFormField(
              controller: _phone.number,
              enabled: !_saving,
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumberNational],
              decoration: field(l10n.phoneLabel, Icons.phone_outlined).copyWith(
                hintText: country.phoneExample,
                prefixIcon: PhoneCountryPrefix(
                  controller: _phone,
                  enabled: !_saving,
                ),
              ),
              // Every account (buyer, workshop, seller) must keep a number.
              validator: (value) => _phone.validate(l10n, value),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            initialValue: widget.details.email,
            enabled: false,
            decoration: field(
              l10n.emailLabel,
              Icons.mail_outline_rounded,
            ).copyWith(helperText: l10n.accountEmailLocked, helperMaxLines: 3),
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
