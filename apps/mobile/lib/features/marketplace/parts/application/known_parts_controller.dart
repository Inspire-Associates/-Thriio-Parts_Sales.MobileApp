import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/device_store.dart';
import '../../../../shared/models/part_summary.dart';
import '../../home/data/home_sample_data.dart';

/// The parts the phone can show by id: the samples, and the API's parts seen
/// in search results. The cart and saved parts keep ids only, so they look
/// their parts up here.
///
/// The API's parts are kept on the phone (the most recent [limit]), so the
/// cart still shows them after the app restarts. Prices shown from here may
/// be out of date: the server sets them when the order is placed.
class KnownPartsController extends Notifier<Map<String, PartSummary>> {
  static const String storageKey = 'thriio_known_parts';
  static const int limit = 200;

  /// Samples are not stored: the app has them.
  static final Map<String, PartSummary> _samples = {
    for (final part in HomeSampleData.featuredParts) part.id: part,
  };

  /// The API's parts, oldest first.
  final List<PartSummary> _remote = [];

  @override
  Map<String, PartSummary> build() {
    unawaited(_restore());
    return Map.unmodifiable(_samples);
  }

  Future<void> _restore() async {
    final saved = await ref.read(deviceStoreProvider).read(storageKey);
    if (!ref.mounted || saved is! List) return;
    final restored = [for (final item in saved) ?PartSummary.fromJson(item)];
    // Parts seen while loading are newer.
    final seen = {for (final part in _remote) part.id};
    _remote.insertAll(0, restored.where((part) => !seen.contains(part.id)));
    _publish(save: false);
  }

  /// Adds or refreshes [parts] (newest last).
  void remember(Iterable<PartSummary> parts) {
    final fresh = [
      for (final part in parts)
        if (!_samples.containsKey(part.id)) part,
    ];
    if (fresh.isEmpty) return;
    final ids = {for (final part in fresh) part.id};
    _remote
      ..removeWhere((part) => ids.contains(part.id))
      ..addAll(fresh);
    if (_remote.length > limit) _remote.removeRange(0, _remote.length - limit);
    _publish(save: true);
  }

  void _publish({required bool save}) {
    state = Map.unmodifiable({
      ..._samples,
      for (final part in _remote) part.id: part,
    });
    if (save) {
      unawaited(
        ref.read(deviceStoreProvider).write(storageKey, [
          for (final part in _remote) part.toJson(),
        ]),
      );
    }
  }
}

final knownPartsProvider =
    NotifierProvider<KnownPartsController, Map<String, PartSummary>>(
      KnownPartsController.new,
    );
