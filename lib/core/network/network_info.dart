import 'dart:async';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

/// Class untuk mengecek koneksi internet.
/// Bisa digunakan secara independen tanpa bergantung pada ApiClient.
abstract final class NetworkInfo {
  static final InternetConnection _instance = InternetConnection();

  static InternetConnection get instance => _instance;

  /// Cek apakah internet sedang tersambung
  static Future<bool> get isConnected async {
    return await instance.hasInternetAccess;
  }

  /// Listen perubahan koneksi internet
  static Stream<InternetStatus> get onStatusChange {
    return instance.onStatusChange;
  }

  /// Cek status koneksi internet saat ini
  static Future<InternetStatus> get status async {
    return await instance.internetStatus;
  }
}
