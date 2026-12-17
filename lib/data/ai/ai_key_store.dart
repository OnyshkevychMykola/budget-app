import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The owner's Claude API key: on this phone only, never synced.
abstract class AiKeyStore {
  Future<String?> read();
  Future<void> write(String key);
  Future<void> delete();
}

class SecureAiKeyStore implements AiKeyStore {
  const SecureAiKeyStore();
  static const _storage = FlutterSecureStorage();
  static const _name = 'ai.key';

  @override
  Future<String?> read() => _storage.read(key: _name);
  @override
  Future<void> write(String key) => _storage.write(key: _name, value: key);
  @override
  Future<void> delete() => _storage.delete(key: _name);
}

class MemoryAiKeyStore implements AiKeyStore {
  String? key;
  @override
  Future<String?> read() async => key;
  @override
  Future<void> write(String k) async => key = k;
  @override
  Future<void> delete() async => key = null;
}
