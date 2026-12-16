import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/theme/app_radius.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../../../l10n/app_localizations.dart';
import '../../../../auth/domain/entities/account_details.dart';
import '../../../../auth/domain/repositories/auth_repository.dart';
import '../../../../auth/presentation/widgets/auth_ui.dart';
import '../../../application/account_controller.dart';

/// Opens an account page on top of the tabs.
void openAccountPage(BuildContext context, Widget page) {
  Navigator.of(
    context,
    rootNavigator: true,
  ).push(MaterialPageRoute<void>(builder: (_) => page));
}

/// Common frame of every account page: title, back button, centred content.
class AccountDetailScaffold extends StatelessWidget {
  const AccountDetailScaffold({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A white card holding related content.
class DetailCard extends StatelessWidget {
  const DetailCard({super.key, required this.children, this.title});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Semantics(
                    header: true,
                    child: Text(
                      title!,
                      style: AppTypography.sectionHeading.copyWith(
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

/// A small label with its value underneath.
class DetailRow extends StatelessWidget {
  const DetailRow(this.label, this.value, {super.key});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final text = value?.trim() ?? '';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTypography.supporting.copyWith(fontSize: 12)),
            const SizedBox(height: 3),
            Text(
              text.isEmpty
                  ? AppLocalizations.of(context).accountNotProvided
                  : text,
              style: AppTypography.body.copyWith(fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

/// Loads the signed-in user's details and builds [builder] with them,
/// with a spinner while loading and a retry button on failure.
class AccountDetailsLoader extends ConsumerWidget {
  const AccountDetailsLoader({
    super.key,
    required this.title,
    required this.builder,
  });

  final String title;
  final List<Widget> Function(AccountDetails details) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final details = ref.watch(accountDetailsProvider);

    return AccountDetailScaffold(
      title: title,
      children: details.when(
        data: builder,
        loading: () => const [
          Padding(
            padding: EdgeInsets.only(top: 80),
            child: Center(child: CircularProgressIndicator()),
          ),
        ],
        error: (error, _) => [
          const SizedBox(height: 64),
          const Icon(
            Icons.cloud_off_rounded,
            size: 64,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 16),
          Text(
            error is AuthFailure
                ? authFailureMessage(l10n, error)
                : l10n.authNetworkError,
            textAlign: TextAlign.center,
            style: AppTypography.body,
          ),
          const SizedBox(height: 16),
          Center(
            child: OutlinedButton(
              onPressed: () => ref.invalidate(accountDetailsProvider),
              child: Text(l10n.accountTryAgain),
            ),
          ),
        ],
      ),
    );
  }
}
