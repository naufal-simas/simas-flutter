import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Enum untuk semua key secure storage
abstract final class SecureStorageKeys {
  /// Structured storage untuk auth tokens sebagai object
  static const String authTokens = 'auth_tokens';
  static const String userData = 'user_data';

  // KYC related
  static const String ktpImage = 'ktp_image'; // KtpImageModel (path gambar KTP)
  static const String kycFormData = 'kyc_form_data'; // KtpFormModel (data form)
  static const String kycFace = 'kyc_face'; // String (path gambar wajah KYC)
}

/// Class utility untuk operasi secure storage secara async.
/// Menyimpan data sensitif seperti token dan data user.
abstract final class SecureStorage {
  // ─── Singleton ──────────────────────────────────────────────
  static final FlutterSecureStorage _instance = FlutterSecureStorage();

  static FlutterSecureStorage get instance => _instance;

  // ─── String ────────────────────────────────────────────────
  static Future<void> setString(String key, String value) async {
    await instance.write(key: key, value: value);
  }

  static Future<String?> getString(String key) async {
    return instance.read(key: key);
  }

  // ─── Int ───────────────────────────────────────────────────
  static Future<void> setInt(String key, int value) async {
    await instance.write(key: key, value: value.toString());
  }

  static Future<int?> getInt(String key) async {
    final value = await instance.read(key: key);
    if (value == null) return null;
    return int.tryParse(value);
  }

  // ─── Bool ──────────────────────────────────────────────────
  static Future<void> setBool(String key, bool value) async {
    await instance.write(key: key, value: value.toString());
  }

  static Future<bool> getBool(String key, {bool defaultValue = false}) async {
    final value = await instance.read(key: key);
    if (value == null) return defaultValue;
    return value == 'true';
  }

  // ─── Map/Object ────────────────────────────────────────────
  static Future<void> setMap(String key, Map<String, dynamic> value) async {
    await instance.write(key: key, value: jsonEncode(value));
  }

  static Future<Map<String, dynamic>?> getMap(String key) async {
    final jsonString = await instance.read(key: key);
    if (jsonString == null) return null;
    return jsonDecode(jsonString) as Map<String, dynamic>;
  }

  // ─── Check Key Exists ──────────────────────────────────────
  static Future<bool> containsKey(String key) async {
    return instance.containsKey(key: key);
  }

  // ─── Remove ───────────────────────────────────────────────
  static Future<void> remove(String key) async {
    await instance.delete(key: key);
  }

  // ─── Clear All ─────────────────────────────────────────────
  static Future<void> clearAll() async {
    await instance.deleteAll();
  }
}
