import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Enum untuk semua key storage
abstract final class StorageKeys {
  // Tambahkan storage keys di sini sesuai kebutuhan fitur
}

/// Class utility untuk operasi SharedPreferences secara async.
/// Menggunakan SharedPreferencesAsync untuk performa terbaik.
abstract final class LocalStorage {
  // ─── Singleton ──────────────────────────────────────────────
  static final SharedPreferencesAsync _instance = SharedPreferencesAsync();

  static SharedPreferencesAsync get instance => _instance;

  // ─── String ────────────────────────────────────────────────
  static Future<void> setString(String key, String value) async {
    await instance.setString(key, value);
  }

  static Future<String?> getString(String key) async {
    return instance.getString(key);
  }

  // ─── Int ───────────────────────────────────────────────────
  static Future<void> setInt(String key, int value) async {
    await instance.setInt(key, value);
  }

  static Future<int?> getInt(String key) async {
    return instance.getInt(key);
  }

  // ─── Double ────────────────────────────────────────────────
  static Future<void> setDouble(String key, double value) async {
    await instance.setDouble(key, value);
  }

  static Future<double?> getDouble(String key) async {
    return instance.getDouble(key);
  }

  // ─── Bool ──────────────────────────────────────────────────
  static Future<void> setBool(String key, bool value) async {
    await instance.setBool(key, value);
  }

  static Future<bool> getBool(String key, {bool defaultValue = false}) async {
    final value = await instance.getBool(key);
    return value ?? defaultValue;
  }

  // ─── List<String> ─────────────────────────────────────────
  static Future<void> setStringList(String key, List<String> value) async {
    await instance.setStringList(key, value);
  }

  static Future<List<String>?> getStringList(String key) async {
    return instance.getStringList(key);
  }

  // ─── Map/Object ────────────────────────────────────────────
  static Future<void> setMap(String key, Map<String, dynamic> value) async {
    await instance.setString(key, jsonEncode(value));
  }

  static Future<Map<String, dynamic>?> getMap(String key) async {
    final jsonString = await instance.getString(key);
    if (jsonString == null) return null;
    return jsonDecode(jsonString) as Map<String, dynamic>;
  }

  static Future<void> setListMap(
    String key,
    List<Map<String, dynamic>> value,
  ) async {
    await instance.setString(key, jsonEncode(value));
  }

  static Future<List<Map<String, dynamic>>?> getListMap(String key) async {
    final jsonString = await instance.getString(key);
    if (jsonString == null) return null;
    final decoded = jsonDecode(jsonString) as List<dynamic>;
    return decoded.cast<Map<String, dynamic>>();
  }

  // ─── Check Key Exists ──────────────────────────────────────
  static Future<bool> containsKey(String key) async {
    return instance.containsKey(key);
  }

  // ─── Remove ───────────────────────────────────────────────
  static Future<void> remove(String key) async {
    await instance.remove(key);
  }

  // ─── Clear All ─────────────────────────────────────────────
  static Future<void> clearAll() async {
    await instance.clear();
  }

  // ─── Get All Keys ──────────────────────────────────────────
  static Future<Set<String>> getAllKeys() async {
    return instance.getKeys();
  }
}
