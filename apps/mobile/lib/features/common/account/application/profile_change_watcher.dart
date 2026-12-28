import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/domain/entities/account_details.dart';
import '../../auth/domain/repositories/auth_repository.dart';
import '../../auth/presentation/providers/auth_repository_provider.dart';
import '../../auth/presentation/providers/current_user_provider.dart';
import 'account_controller.dart';

/// The admin's decision on the signed-in seller's name / phone change, until
/// the seller has read it. Null when there is nothing to show.
///
/// Checks when a seller signs in or the app opens, and every [interval]
/// while a change is waiting, so the answer shows without reopening the app.
final profileChangeWatcherProvider =
    NotifierProvider<ProfileChangeWatcher, ProfileChangeDecision?>(
      ProfileChangeWatcher.new,
    );

class ProfileChangeWatcher extends Notifier<ProfileChangeDecision?> {
  static const Duration interval = Duration(seconds: 20);

  Timer? _timer;
  bool _checking = false;
  bool _paused = false;

  /// Read in this session: an answer already on its way can't bring it back.
  final Set<String> _read = {};

  String? _seller;

  @override
  ProfileChangeDecision? build() {
    _seller = ref.watch(
      currentUserProvider.select(
        (user) => user?.role == 'SELLER' ? user!.email : null,
      ),
    );
    ref.onDispose(() => _timer?.cancel());
    if (_seller != null) unawaited(Future.microtask(check));
    return null;
  }

  /// Asks the server now. Also called after a change is sent for approval.
  Future<void> check() async {
    if (!ref.mounted || _seller == null || _checking) return;
    _checking = true;
    _timer?.cancel();
    var again = true;

    try {
      final account = await ref.read(authRepositoryProvider).fetchAccount();
      if (!ref.mounted) return;

      again = account.pendingChange != null;
      final decision = account.changeDecision;
      if (decision != null &&
          decision.id != state?.id &&
          !_read.contains(decision.id)) {
        state = decision;
        // Open screens show the new details, without the "waiting" note.
        ref.invalidate(accountDetailsProvider);
      }
    } on AuthFailure {
      // Offline: tries again later.
    } finally {
      _checking = false;
    }

    if (again && !_paused && ref.mounted) _timer = Timer(interval, check);
  }

  /// The app went to the background: no requests until [resume].
  void pause() {
    _paused = true;
    _timer?.cancel();
  }

  void resume() {
    _paused = false;
    unawaited(check());
  }

  /// The seller has read [decision]: it is not shown again, on any phone.
  Future<void> markRead(ProfileChangeDecision decision) async {
    _read.add(decision.id);
    if (state?.id == decision.id) state = null;
    try {
      await ref.read(authRepositoryProvider).markDecisionSeen(decision.id);
    } on AuthFailure {
      // Offline: it shows once more the next time the app starts.
    }
  }
}
