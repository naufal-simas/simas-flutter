import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simas_mobile/app/providers/app_providers.dart';

/// Inisialisasi level aplikasi yang harus selesai SEBELUM widget pertama
/// dirender dan sebelum provider auth membaca data dari storage.
///
/// Saat ini berisi pembersihan sisa Keychain di iOS (install baru / reinstall).
abstract final class AppBootstrap {
  static Future<void> initialize() async {
    WidgetsFlutterBinding.ensureInitialized();

    final container = ProviderContainer();
    try {
      await container.read(keychainCleanerProvider).clearIfFirstLaunch();
    } catch (error) {
      // Bootstrap tidak boleh menggagalkan startup aplikasi.
      debugPrint('AppBootstrap: keychain cleanup gagal: $error');
    } finally {
      container.dispose();
    }
  }
}
