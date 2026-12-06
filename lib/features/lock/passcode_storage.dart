import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PasscodeStorage {
  PasscodeStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _passcodeKey = 'dream_journal_passcode';
  static const _lockEnabledKey = 'dream_journal_lock_enabled';

  final FlutterSecureStorage _storage;

  Future<bool> hasPasscode() async {
    return await _storage.read(key: _passcodeKey) != null;
  }

  Future<bool> isAppLockEnabled() async {
    final flag = await _storage.read(key: _lockEnabledKey);
    if (flag == null) return true;
    return flag == 'true';
  }

  Future<void> setAppLockEnabled(bool enabled) async {
    await _storage.write(
      key: _lockEnabledKey,
      value: enabled ? 'true' : 'false',
    );
  }

  Future<void> savePasscode(String passcode) async {
    await _storage.write(key: _passcodeKey, value: passcode);
  }

  Future<bool> verifyPasscode(String passcode) async {
    final savedPasscode = await _storage.read(key: _passcodeKey);
    return savedPasscode != null && savedPasscode == passcode;
  }
}
