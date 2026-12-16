import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../l10n/app_localizations.dart';
import '../../../../../../shared/widgets/buttons/app_primary_button.dart';
import '../../../../auth/domain/entities/account_details.dart';
import '../../../../auth/domain/repositories/auth_repository.dart';
import '../../../../auth/presentation/providers/auth_repository_provider.dart';
import '../../../../auth/presentation/widgets/auth_ui.dart';
import 'account_detail_scaffold.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key, this.title});

  /// Defaults to "Edit profile". Workshops open this as
  /// "Representative details".
  final String? title;

  @override
  Widget build(BuildContext context) {
    return AccountDetailsLoader(
      title: title ?? AppLocalizations.of(context).accountEditProfile,
      builder: (details) => [_ProfileForm(details: details)],
    );
  }
}

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({required this.details});

  final AccountDetails details;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  static final RegExp _phonePattern = RegExp(r'^\+?[\d\s().-]{8,20}$');

  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.details.fullName);
  late final _phone = TextEditingController(text: widget.details.phone ?? '');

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
    final phone = _phone.text.trim();

    setState(() => _saving = true);

    try {
      await ref
          .read(authRepositoryProvider)
          .updateProfile(
            fullName: _name.text.trim(),
            phone: phone.isEmpty ? null : phone,
          );

      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.accountProfileSaved),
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
          TextFormField(
            controller: _phone,
            enabled: !_saving,
            keyboardType: TextInputType.phone,
            autofillHints: const [AutofillHints.telephoneNumber],
            decoration: field(
              l10n.phoneLabel,
              Icons.phone_outlined,
            ).copyWith(hintText: l10n.phoneHint),
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty || _phonePattern.hasMatch(text)) return null;
              return l10n.phoneInvalid;
            },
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
