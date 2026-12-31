import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_constants.dart';

/// Safe persistence wrapper around [SharedPreferences].
///
/// Uses bounded timeouts and catches platform errors so the app never freezes
/// or stays stuck on a loading spinner if local storage is unavailable.
class StorageService {
  SharedPreferences? _prefs;
  final Map<String, Object> _memoryFallback = {};
  bool _initialized = false;

  bool get isReady => _initialized;

  Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance().timeout(AppConstants.storageTimeout);
    } catch (_) {
      _prefs = null;
    } finally {
      _initialized = true;
    }
  }

  String? getString(String key) {
    try {
      return _prefs?.getString(key) ?? (_memoryFallback[key] as String?);
    } catch (_) {
      return _memoryFallback[key] as String?;
    }
  }

  Future<void> setString(String key, String value) async {
    _memoryFallback[key] = value;
    try {
      await _prefs?.setString(key, value);
    } catch (_) {}
  }

  List<String> getStringList(String key) {
    try {
      final list = _prefs?.getStringList(key);
      if (list != null) return List<String>.from(list);
      final fallback = _memoryFallback[key];
      if (fallback is List<String>) return List<String>.from(fallback);
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<void> setStringList(String key, List<String> values) async {
    _memoryFallback[key] = List<String>.from(values);
    try {
      await _prefs?.setStringList(key, values);
    } catch (_) {}
  }

  int getInt(String key, {int defaultValue = 0}) {
    try {
      return _prefs?.getInt(key) ?? (_memoryFallback[key] as int?) ?? defaultValue;
    } catch (_) {
      return defaultValue;
    }
  }

  Future<void> setInt(String key, int value) async {
    _memoryFallback[key] = value;
    try {
      await _prefs?.setInt(key, value);
    } catch (_) {}
  }

  Future<void> remove(String key) async {
    _memoryFallback.remove(key);
    try {
      await _prefs?.remove(key);
    } catch (_) {}
  }

  List<Map<String, dynamic>> getJsonList(String key) {
    final raw = getString(key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<void> setJsonList(String key, List<Map<String, dynamic>> items) async {
    await setString(key, jsonEncode(items));
  }

  Map<String, dynamic>? getJsonMap(String key) {
    final raw = getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> setJsonMap(String key, Map<String, dynamic> map) async {
    await setString(key, jsonEncode(map));
  }
}
