import 'dart:convert';

import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final class AndroidSessionStorage implements OfflineSessionStorage {
  AndroidSessionStorage(String namespace, {required this.clearQueueCache})
    : _key = 'frizeraj_session_$namespace';

  final String _key;
  final Future<void> Function() clearQueueCache;
  final _storage = const FlutterSecureStorage();

  @override
  Future<String?> read() async {
    final stored = await _storage.read(key: _key);
    if (stored == null || !stored.startsWith('{')) return stored;
    return jsonObject(jsonDecode(stored))['token'] as String;
  }

  @override
  Future<AuthSession?> readSession() async {
    final stored = await _storage.read(key: _key);
    if (stored == null || !stored.startsWith('{')) return null;
    final value = jsonObject(jsonDecode(stored));
    return AuthSession(
      user: userFromDto(UserDto.fromJson(jsonObject(value['user']))),
      expiresAt: DateTime.parse(value['expiresAt'] as String),
    );
  }

  @override
  Future<void> write(String token) => _storage.write(key: _key, value: token);

  @override
  Future<void> writeSession(String token, AuthSession session) =>
      _storage.write(
        key: _key,
        value: jsonEncode({
          'token': token,
          'user': userToDto(session.user).toJson(),
          'expiresAt': session.expiresAt.toUtc().toIso8601String(),
        }),
      );

  @override
  Future<void> clear() async {
    await clearQueueCache();
    await _storage.delete(key: _key);
  }
}
