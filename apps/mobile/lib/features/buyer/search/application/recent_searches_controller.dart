import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/device_store.dart';
import '../../../common/auth/presentation/providers/current_user_provider.dart';
import '../data/part_search.dart';

/// The buyer's last searches, newest first, kept on the phone. Like saved
/// vehicles, they are emptied when a signed-in account logs out or another
/// account signs in, so one person never sees another's searches.
class RecentSearchesController extends Notifier<List<PartSearchQuery>> {
  static const String storageKey = 'thriio_recent_searches';
  static const int limit = 20;

  @override
  List<PartSearchQuery> build() {
    ref.listen(currentUserProvider.select((user) => user?.email), (
      previous,
      next,
    ) {
      if (previous != null && previous != next) clear();
    });
    unawaited(_restore());
    return const [];
  }

  Future<void> _restore() async {
    final saved = await ref.read(deviceStoreProvider).read(storageKey);
    if (!ref.mounted || saved is! List) return;
    final restored = [
      for (final item in saved) ?PartSearchQuery.fromJson(item),
    ];
    // Searches made while loading come first.
    _save([
      ...state,
      for (final query in restored)
        if (!state.any(query.sameAs)) query,
    ]);
  }

  /// Puts [query] first, once.
  void add(PartSearchQuery query) => _save([
    query,
    for (final other in state)
      if (!other.sameAs(query)) other,
  ]);

  void remove(PartSearchQuery query) => _save([
    for (final other in state)
      if (other != query) other,
  ]);

  void clear() => _save(const []);

  void _save(List<PartSearchQuery> searches) {
    state = List.unmodifiable(searches.take(limit));
    unawaited(
      ref
          .read(deviceStoreProvider)
          .write(
            storageKey,
            state.isEmpty ? null : [for (final query in state) query.toJson()],
          ),
    );
  }
}

final recentSearchesProvider =
    NotifierProvider<RecentSearchesController, List<PartSearchQuery>>(
      RecentSearchesController.new,
    );
