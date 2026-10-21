import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'api_client.dart';

/// A single secure record keeps each access/refresh pair consistent.
class PlatformTokenStore implements TokenStore {
  const PlatformTokenStore();
  static const _key = 'foreverlife.session.v1';
  static const _storage = FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.unlocked_this_device,
      synchronizable: false,
    ),
  );
  @override
  Future<String?> read() => _storage.read(key: _key);
  @override
  Future<void> write(String value) => _storage.write(key: _key, value: value);
  @override
  Future<void> clear() => _storage.delete(key: _key);
}
