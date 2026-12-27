import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureApiKeyStore {
  SecureApiKeyStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _keyName = 'gemini_api_key';

  final FlutterSecureStorage _storage;

  Future<String?> readApiKey() => _storage.read(key: _keyName);

  Future<bool> hasApiKey() async =>
      (await readApiKey())?.trim().isNotEmpty ?? false;

  Future<void> saveApiKey(String value) async {
    final key = value.trim();
    if (key.isEmpty) {
      throw ArgumentError.value(value, 'value', 'API key tidak boleh kosong.');
    }
    await _storage.write(key: _keyName, value: key);
  }

  Future<void> deleteApiKey() => _storage.delete(key: _keyName);
}
