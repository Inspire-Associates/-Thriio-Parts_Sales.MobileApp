import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/device_store.dart';
import '../../../common/auth/presentation/providers/current_user_provider.dart';

/// Parts saved with the heart, newest first. Kept on the phone like the
/// cart: a guest's saved parts stay when they sign in, and are emptied when
/// a signed-in account logs out or another account signs in.
class SavedPartsController extends Notifier<List<String>> {
  static const String storageKey = 'thriio_saved_parts';

  @override
  List<String> build() {
    ref.listen(currentUserProvider.select((user) => user?.email), (
      previous,
      next,
    ) {
      if (previous != null && previous != next) _save(const []);
    });
    unawaited(_restore());
    return const [];
  }

  Future<void> _restore() async {
    final saved = await ref.read(deviceStoreProvider).read(storageKey);
    if (!ref.mounted || saved is! List) return;

    final restored = [
      for (final id in saved)
        if (id is String) id,
    ];
    if (restored.isEmpty) return;

    // Saved while loading: newest first, no duplicates.
    _save({...state, ...restored}.toList());
  }

  bool isSaved(String partId) => state.contains(partId);

  /// Saves or removes [partId]. True when it is now saved.
  bool toggle(String partId) {
    if (state.contains(partId)) {
      _save([...state]..remove(partId));
      return false;
    }
    _save([partId, ...state]);
    return true;
  }

  void remove(String partId) => _save([...state]..remove(partId));

  void _save(List<String> ids) {
    state = ids;
    unawaited(
      ref.read(deviceStoreProvider).write(storageKey, ids.isEmpty ? null : ids),
    );
  }
}

final savedPartsProvider = NotifierProvider<SavedPartsController, List<String>>(
  SavedPartsController.new,
);
