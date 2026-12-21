import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Small JSON values kept on the phone between launches (cart, saved
/// parts). Nothing personal: part ids and quantities only.
abstract interface class DeviceStore {
  Future<Object?> read(String key);
  Future<void> write(String key, Object? value);
}

class SharedPreferencesDeviceStore implements DeviceStore {
  const SharedPreferencesDeviceStore();

  @override
  Future<Object?> read(String key) async {
    try {
      final text = (await SharedPreferences.getInstance()).getString(key);
      return text == null ? null : jsonDecode(text);
    } catch (_) {
      // Unreadable or no storage (tests): start empty.
      return null;
    }
  }

  @override
  Future<void> write(String key, Object? value) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      if (value == null) {
        await preferences.remove(key);
      } else {
        await preferences.setString(key, jsonEncode(value));
      }
    } catch (_) {
      // Kept in memory for this session.
    }
  }
}

/// In memory only: for tests.
class MemoryDeviceStore implements DeviceStore {
  MemoryDeviceStore([Map<String, Object?>? values]) : values = {...?values};

  final Map<String, Object?> values;

  @override
  Future<Object?> read(String key) async => values[key];

  @override
  Future<void> write(String key, Object? value) async {
    if (value == null) {
      values.remove(key);
    } else {
      values[key] = value;
    }
  }
}

final deviceStoreProvider = Provider<DeviceStore>(
  (ref) => const SharedPreferencesDeviceStore(),
);
