import 'package:flutter/foundation.dart';
import 'package:simas_mobile/core/storage/local_storage.dart';
import 'package:simas_mobile/core/storage/secure_storage.dart';

/// Membersihkan data Keychain di iOS saat aplikasi ter-install untuk pertama kali.
///
/// Di iOS, [FlutterSecureStorage] menyimpan data di Keychain (system level service).
/// Keychain tidak ikut terhapus saat aplikasi di-uninstall, sehingga data lama
/// (token, cache user, data KYC) bisa "bocor" ke instalasi baru.
///
/// SharedPreferences (penyimpanan flag) ikut terhapus saat app di-uninstall,
/// sehingga flag `is_first_app_launch` kembali menjadi `null` dan aplikasi
/// bisa mendeteksi bahwa ini adalah instalasi baru / reinstall.
abstract class KeychainCleaner {
  /// Menghapus seluruh isi secure storage HANYA jika:
  /// - Platform adalah iOS (di Android, Keystore ikut terhapus saat uninstall), dan
  /// - Ini adalah launch pertama aplikasi (install baru atau reinstall).
  ///
  /// Tidak men-throw: kegagalan cleanup tidak boleh memblokir startup aplikasi.
  Future<void> clearIfFirstLaunch();
}

class KeychainCleanerImpl implements KeychainCleaner {
  const KeychainCleanerImpl();

  @override
  Future<void> clearIfFirstLaunch() async {
    // Hanya relevan di iOS. Di platform lain (Android/Web/desktop) tidak ada
    // masalah sisa Keychain, jadi seluruh proses ini dilewati.
    if (defaultTargetPlatform != TargetPlatform.iOS) return;

    try {
      final isFirstLaunch = await LocalStorage.getBool(
        StorageKeys.isFirstAppLaunch,
        defaultValue: true,
      );

      if (!isFirstLaunch) return;

      // Bersihkan sisa data Keychain dari instalasi sebelumnya.
      await SecureStorage.clearAll();

      // Tandai agar launch berikutnya melewati proses ini.
      await LocalStorage.setBool(StorageKeys.isFirstAppLaunch, false);
    } catch (error) {
      // Cleanup bersifat best-effort: jangan ganggu flow startup.
      debugPrint('KeychainCleaner: gagal membersihkan secure storage: $error');
    }
  }
}
