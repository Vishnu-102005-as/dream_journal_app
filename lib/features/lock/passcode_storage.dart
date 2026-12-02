import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PasscodeStorage {
  PasscodeStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _passcodeKey = 'dream_journal_passcode';

  final FlutterSecureStorage _storage;

  Future<bool> hasPasscode() async {
    return await _storage.read(key: _passcodeKey) != null;
  }
  Future<void> savePasscode(String passcode) async {
    await _storage.write(key: _passcodeKey, value: passcode);
  }
  Future<bool> verifyPasscode(String passcode) async{
    final savedPasscode = await _storage.read(key: _passcodeKey);
    return savedPasscode != null && savedPasscode == passcode;
  }
}
