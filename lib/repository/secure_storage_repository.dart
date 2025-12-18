import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageRepository {
  final _storage = const FlutterSecureStorage(
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device),
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static const String _sessionTokenKey = "session_token";
  static const String _userIdKey = "user_id";
  static const String _eventIdKey = "event_id";
  static const String _storeIdKey = "store_id";
  static const String _userTypeKey = "user_type";

  Future<void> _writeSecureData(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } catch (e) {
      debugPrint("SecureStorage: Failed to write data for key '$key'. Error: $e");
    }
  }

  Future<String?> _readSecureData(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (e) {
      debugPrint("SecureStorage: Failed to read data for key '$key'. Error: $e");
      return null;
    }
  }

  Future<void> saveSessionToken(String token) =>
      _writeSecureData(_sessionTokenKey, token);
  Future<void> saveUserId(String userId) => _writeSecureData(_userIdKey, userId);
  Future<void> saveEventId(String eventId) => _writeSecureData(_eventIdKey, eventId);
  Future<void> saveStoreId(String storeId) => _writeSecureData(_storeIdKey, storeId);
  Future<void> saveUserType(String userType) => _writeSecureData(_userTypeKey, userType);

  Future<String?> getSessionToken() => _readSecureData(_sessionTokenKey);
  Future<String?> getUserId() => _readSecureData(_userIdKey);
  Future<String?> getEventId() => _readSecureData(_eventIdKey);
  Future<String?> getStoreId() => _readSecureData(_storeIdKey);
  Future<String?> getUserType() => _readSecureData(_userTypeKey);

  Future<void> deleteCredentials() async {
    try {
      await _storage.deleteAll();
      debugPrint("SecureStorage: All credentials deleted successfully");
    } catch (e) {
      debugPrint("SecureStorage: Error deleting credentials: $e");
      rethrow;
    }
  }

  Future<bool> areCredentialsCleared() async {
    try {
      final allValues = await _storage.readAll();
      return allValues.isEmpty;
    } catch (e) {
      debugPrint("SecureStorage: Error verifying credentials cleared: $e");
      return false;
    }
  }
}
