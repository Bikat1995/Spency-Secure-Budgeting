import 'dart:convert';
import 'dart:math';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'secure_storage_service.g.dart';

@Riverpod(keepAlive: true)
SecureStorageService secureStorageService(SecureStorageServiceRef ref) {
  return SecureStorageService();
}

class SecureStorageService {
  final _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  static const _dbKeyPath = 'secure_db_key';

  Future<String> getOrCreateDatabaseKey() async {
    String? existingKey = await _storage.read(key: _dbKeyPath);
    if (existingKey != null) {
      return existingKey;
    }

    // Generate a cryptographically secure 256-bit AES key (32 bytes)
    final random = Random.secure();
    final keyBytes = List<int>.generate(32, (_) => random.nextInt(256));
    final newKey = base64UrlEncode(keyBytes);

    await _storage.write(key: _dbKeyPath, value: newKey);
    return newKey;
  }

  Future<String?> read({required String key}) async {
    return await _storage.read(key: key);
  }

  Future<void> write({required String key, required String value}) async {
    await _storage.write(key: key, value: value);
  }

  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
