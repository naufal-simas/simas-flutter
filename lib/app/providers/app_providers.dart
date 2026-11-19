import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simas_mobile/core/storage/keychain_cleaner.dart';

/// Dependency injection untuk [KeychainCleaner].
///
/// Dipakai oleh app bootstrap saat startup untuk membersihkan sisa data
/// Keychain pada iOS (install baru / reinstall).
final keychainCleanerProvider = Provider<KeychainCleaner>((ref) {
  return const KeychainCleanerImpl();
});
