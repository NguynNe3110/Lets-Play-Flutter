import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

/// Guest credentials are stored separately per room to avoid lost updates when
/// create/join operations complete concurrently.
@LazySingleton()
class RoomTokenStore {
  const RoomTokenStore(this._storage);

  final FlutterSecureStorage _storage;
  static const _prefix = 'lets_play.room_token.';

  Future<String?> read(String roomId) => _storage.read(key: '$_prefix$roomId');

  Future<void> save(String roomId, String token) =>
      _storage.write(key: '$_prefix$roomId', value: token);

  Future<void> remove(String roomId) => _storage.delete(key: '$_prefix$roomId');

  Future<Map<String, String>> readAll() async {
    final values = await _storage.readAll();
    return {
      for (final entry in values.entries)
        if (entry.key.startsWith(_prefix) && entry.value.isNotEmpty)
          entry.key.substring(_prefix.length): entry.value,
    };
  }
}
