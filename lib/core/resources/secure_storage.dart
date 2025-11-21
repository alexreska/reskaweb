import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';

/// Central wrapper for secure persistence.
///
/// iOS:
///  * Uses Keychain with accessibility `first_unlock_this_device` to allow background tasks
///    after first unlock (more secure than `always` but still practical).
///  * If you later add biometric gating, you can override per-call with
///    `IOSOptions(accessibility: KeychainAccessibility.passcode, authenticationRequired: true)`.
///  * To persist across app reinstalls, you'd add a Keychain Access Group entitlement.
///
/// Android:
///  * Uses EncryptedSharedPreferences (MasterKey AES-256 GCM) with auto reset on crypto error.
///  * `preferencesKeyPrefix` isolates our namespace to avoid collisions.
///
/// Web / Desktop: best-effort storage; still treat server revocation as primary security measure.
class SecureStorage {
  late final FlutterSecureStorage _storage;

  SecureStorage() {
    const aOptions = AndroidOptions(
      encryptedSharedPreferences: true,
      resetOnError: true,
      preferencesKeyPrefix: 'jetlag_',
    );
    const iOptions = IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
      synchronizable: false, // Set true to sync via iCloud Keychain later
    );
    const mOptions = MacOsOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    );
    const lOptions = LinuxOptions();
    const wOptions = WindowsOptions();
    const webOptions = WebOptions(
      dbName: 'jetlag_secure',
      publicKey: 'jetlag_placeholder_key',
    );
    _storage = const FlutterSecureStorage(
      aOptions: aOptions,
      iOptions: iOptions,
      mOptions: mOptions,
      lOptions: lOptions,
      wOptions: wOptions,
      webOptions: webOptions,
    );
    if (kDebugMode) {
      debugPrint('[SecureStorage] Initialized');
    }
  }

  Future<void> write({required String key, required String value}) async {
    await _storage.write(key: key, value: value);
  }

  Future<String?> read({required String key}) async {
    return _storage.read(key: key);
  }

  Future<void> delete({required String key}) async {
    await _storage.delete(key: key);
  }

  Future<void> deleteAll() async => _storage.deleteAll();
}
