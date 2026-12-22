import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/device_store.dart';
import '../../../common/auth/presentation/providers/current_user_provider.dart';
import '../data/vehicle_data.dart';

/// The buyer's saved vehicles (newest first) and the one parts are shown
/// for.
class MyVehicles {
  const MyVehicles({this.saved = const [], this.selectedId});

  final List<Vehicle> saved;
  final String? selectedId;

  Vehicle? get selected {
    for (final vehicle in saved) {
      if (vehicle.id == selectedId) return vehicle;
    }
    return null;
  }
}

/// Kept on the phone like the cart: a guest's vehicles stay when they sign
/// in, and are emptied when a signed-in account logs out or another signs
/// in.
class MyVehiclesController extends Notifier<MyVehicles> {
  static const String storageKey = 'thriio_vehicles';

  @override
  MyVehicles build() {
    ref.listen(currentUserProvider.select((user) => user?.email), (
      previous,
      next,
    ) {
      if (previous != null && previous != next) _save(const MyVehicles());
    });
    unawaited(_restore());
    return const MyVehicles();
  }

  Future<void> _restore() async {
    final saved = await ref.read(deviceStoreProvider).read(storageKey);
    if (!ref.mounted || saved is! Map) return;

    final restored = [
      if (saved['saved'] case final List<Object?> ids)
        for (final id in ids)
          if (id is String) ?VehicleCatalog.byId(id),
    ];
    if (restored.isEmpty) return;

    // Vehicles picked while loading come first.
    final ids = {for (final vehicle in state.saved) vehicle.id};
    _save(
      MyVehicles(
        saved: [
          ...state.saved,
          for (final vehicle in restored)
            if (!ids.contains(vehicle.id)) vehicle,
        ],
        selectedId:
            state.selectedId ??
            (saved['selected'] is String ? saved['selected'] as String : null),
      ),
    );
  }

  /// Saves [vehicle] (first in the list) and shows parts for it.
  void select(Vehicle vehicle) => _save(
    MyVehicles(
      saved: [
        vehicle,
        for (final other in state.saved)
          if (other.id != vehicle.id) other,
      ],
      selectedId: vehicle.id,
    ),
  );

  /// Edits a saved vehicle: [vehicle] takes the place of [oldId] in the
  /// list, and stays the main one if it was. If [vehicle] was already saved
  /// elsewhere in the list, that copy is dropped.
  void replace(String oldId, Vehicle vehicle) {
    if (!state.saved.any((v) => v.id == oldId)) return select(vehicle);
    _save(
      MyVehicles(
        saved: [
          for (final other in state.saved)
            if (other.id == oldId)
              vehicle
            else if (other.id != vehicle.id)
              other,
        ],
        selectedId: state.selectedId == oldId ? vehicle.id : state.selectedId,
      ),
    );
  }

  void remove(String id) {
    final saved = [
      for (final vehicle in state.saved)
        if (vehicle.id != id) vehicle,
    ];
    _save(
      MyVehicles(
        saved: saved,
        // The next one becomes the main vehicle.
        selectedId: state.selectedId == id
            ? saved.firstOrNull?.id
            : state.selectedId,
      ),
    );
  }

  void _save(MyVehicles vehicles) {
    state = vehicles;
    unawaited(
      ref
          .read(deviceStoreProvider)
          .write(
            storageKey,
            vehicles.saved.isEmpty
                ? null
                : {
                    'saved': [for (final vehicle in vehicles.saved) vehicle.id],
                    'selected': vehicles.selectedId,
                  },
          ),
    );
  }
}

final myVehiclesProvider = NotifierProvider<MyVehiclesController, MyVehicles>(
  MyVehiclesController.new,
);
