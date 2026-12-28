import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/app_routes.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../auth/domain/entities/account_details.dart';
import '../../application/profile_change_watcher.dart';

/// Around the whole app: tells a seller, on any screen, that their name or
/// phone change was approved or refused.
class ProfileChangeNotice extends ConsumerStatefulWidget {
  const ProfileChangeNotice({
    super.key,
    required this.router,
    required this.child,
  });

  final GoRouter router;
  final Widget child;

  @override
  ConsumerState<ProfileChangeNotice> createState() =>
      _ProfileChangeNoticeState();
}

class _ProfileChangeNoticeState extends ConsumerState<ProfileChangeNotice> {
  late final AppLifecycleListener _lifecycle;
  bool _showing = false;

  @override
  void initState() {
    super.initState();
    final router = widget.router.routerDelegate;
    router.addListener(_showWhenReady);
    _lifecycle = AppLifecycleListener(
      onHide: () => ref.read(profileChangeWatcherProvider.notifier).pause(),
      onShow: () => ref.read(profileChangeWatcherProvider.notifier).resume(),
    );
  }

  @override
  void dispose() {
    widget.router.routerDelegate.removeListener(_showWhenReady);
    _lifecycle.dispose();
    super.dispose();
  }

  void _showWhenReady() {
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_show()));
  }

  Future<void> _show() async {
    if (!mounted || _showing) return;
    final decision = ref.read(profileChangeWatcherProvider);
    final delegate = widget.router.routerDelegate;
    final context = delegate.navigatorKey.currentContext;
    if (decision == null || context == null) return;
    // The splash screen replaces itself, and would take the message with it.
    if (delegate.currentConfiguration.uri.path == AppRoutes.splash) return;

    _showing = true;
    final read = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _DecisionDialog(decision: decision),
    );
    _showing = false;
    if (!mounted) return;

    if (read ?? false) {
      await ref.read(profileChangeWatcherProvider.notifier).markRead(decision);
    } else {
      // Closed by a page change, not by the seller: show it again.
      _showWhenReady();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(profileChangeWatcherProvider, (_, decision) {
      if (decision != null) _showWhenReady();
    });
    return widget.child;
  }
}

class _DecisionDialog extends StatelessWidget {
  const _DecisionDialog({required this.decision});

  final ProfileChangeDecision decision;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final approved = decision.approved;
    final (name, phone) = (decision.nameChanged, decision.phoneChanged);
    final reason = decision.reason?.trim() ?? '';

    final title = switch ((name, phone)) {
      (true, false) =>
        approved ? l10n.profileNameApproved : l10n.profileNameRefused,
      (false, true) =>
        approved ? l10n.profilePhoneApproved : l10n.profilePhoneRefused,
      _ => approved ? l10n.profileBothApproved : l10n.profileBothRefused,
    };
    final lines = [
      if (!approved) l10n.profileChangeRefusedBody,
      if (!approved && reason.isNotEmpty) l10n.profileChangeReason(reason),
      if (approved) l10n.profileChangeApprovedBody,
      if (approved && name) l10n.profileNewName(decision.fullName),
      if (approved && phone) l10n.profileNewPhone(decision.phone),
    ];

    return PopScope(
      canPop: false,
      child: AlertDialog(
        scrollable: true,
        icon: Icon(
          approved ? Icons.check_circle_rounded : Icons.cancel_rounded,
          color: approved ? AppColors.success : AppColors.error,
          size: 48,
        ),
        title: Text(title, textAlign: TextAlign.center),
        content: Text(lines.join('\n\n'), textAlign: TextAlign.center),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.profileChangeOk),
          ),
        ],
      ),
    );
  }
}
