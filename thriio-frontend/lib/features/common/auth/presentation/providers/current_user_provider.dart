import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/auth_user.dart';
import 'auth_repository_provider.dart';

/// The signed-in user, or null for a guest. Updates on login, registration
/// and logout.
final currentUserProvider = NotifierProvider<CurrentUserNotifier, AuthUser?>(
  CurrentUserNotifier.new,
);

class CurrentUserNotifier extends Notifier<AuthUser?> {
  @override
  AuthUser? build() {
    final repository = ref.watch(authRepositoryProvider);
    final user = repository.currentUser;

    void sync() => state = user.value;
    user.addListener(sync);
    ref.onDispose(() => user.removeListener(sync));

    unawaited(Future.microtask(repository.restoreSession));

    return user.value;
  }
}
