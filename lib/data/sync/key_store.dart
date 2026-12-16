import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Where the household's encryption key lives on this phone.
abstract class KeyStore {
  Future<List<int>?> read(String household);
  Future<void> write(String household, List<int> key);
  Future<void> delete(String household);
}

/// Android Keystore-backed storage.
class SecureKeyStore implements KeyStore {
  const SecureKeyStore();

  static const _storage = FlutterSecureStorage();
  String _name(String h) => 'sync.key.$h';

  @override
  Future<List<int>?> read(String household) async {
    final v = await _storage.read(key: _name(household));
    return v == null ? null : base64.decode(v);
  }

  @override
  Future<void> write(String household, List<int> key) => _storage.write(key: _name(household), value: base64.encode(key));

  @override
  Future<void> delete(String household) => _storage.delete(key: _name(household));
}

class MemoryKeyStore implements KeyStore {
  final keys = <String, List<int>>{};
  @override
  Future<List<int>?> read(String household) async => keys[household];
  @override
  Future<void> write(String household, List<int> key) async => keys[household] = key;
  @override
  Future<void> delete(String household) async => keys.remove(household);
}
