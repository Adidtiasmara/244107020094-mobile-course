import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../domain/repositories/api_key_store.dart';

/// Menyimpan API key di secure storage (Android Keystore).
class SecureApiKeyStore implements ApiKeyStore {
  const SecureApiKeyStore([this._storage = const FlutterSecureStorage()]);

  static const _keyName = 'ai_api_key';

  final FlutterSecureStorage _storage;

  @override
  Future<void> save(String key) => _storage.write(key: _keyName, value: key);

  @override
  Future<String?> read() => _storage.read(key: _keyName);

  @override
  Future<void> clear() => _storage.delete(key: _keyName);
}
