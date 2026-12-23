import 'package:api_client/api_client.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _StoredSession implements OfflineSessionStorage {
  _StoredSession(this.session);

  AuthSession? session;
  String? token = 'demo-token';

  @override
  Future<String?> read() async => token;

  @override
  Future<AuthSession?> readSession() async => session;

  @override
  Future<void> write(String value) async => token = value;

  @override
  Future<void> writeSession(String value, AuthSession session) async {
    token = value;
    this.session = session;
  }

  @override
  Future<void> clear() async {
    token = null;
    session = null;
  }
}

void main() {
  const user = User(id: ClientId('client'), name: 'Boris', role: Role.client);

  RemoteAuthRepository repository(_StoredSession storage, http.Client client) {
    final transport = RemoteTransport(
      Uri.parse('http://localhost'),
      client: client,
    );
    addTearDown(transport.close);
    return RemoteAuthRepository(transport, Role.client, storage: storage);
  }

  test(
    'Važeća Android sesija radi pri prekidu veze i odjava je lokalna',
    () async {
      final value = AuthSession(
        user: user,
        expiresAt: DateTime.now().add(const Duration(hours: 1)),
      );
      final storage = _StoredSession(value);
      final auth = repository(
        storage,
        MockClient((_) async => throw http.ClientException('offline')),
      );

      expect(
        (await auth.restore() as Success<AuthSession?>).value,
        same(value),
      );
      expect(
        (await auth.logout() as Success<LogoutOutcome>).value,
        LogoutOutcome.localOnly,
      );
      expect((await auth.restore() as Success<AuthSession?>).value, isNull);
    },
  );

  test('Odjava uz odgovor servera ima redovan ishod', () async {
    final storage = _StoredSession(null);
    final auth = repository(
      storage,
      MockClient((_) async => http.Response('{}', 200)),
    );

    expect(
      (await auth.logout() as Success<LogoutOutcome>).value,
      LogoutOutcome.serverReached,
    );
    expect(storage.token, isNull);
  });

  test(
    'Istekla ili opozvana sesija se ne otvara iz lokalnih podataka',
    () async {
      final expired = _StoredSession(
        AuthSession(user: user, expiresAt: DateTime.utc(2000)),
      );
      final live = _StoredSession(
        AuthSession(
          user: user,
          expiresAt: DateTime.now().add(const Duration(hours: 1)),
        ),
      );
      final expiredAuth = repository(
        expired,
        MockClient((_) async => throw StateError('Sesija je već istekla')),
      );
      final revokedAuth = repository(
        live,
        MockClient((_) async => http.Response('', 401)),
      );

      for (final (auth, storage) in [
        (expiredAuth, expired),
        (revokedAuth, live),
      ]) {
        final result = await auth.restore() as Failure<AuthSession?>;
        expect(result.error, isA<SessionExpired>());
        expect(await storage.read(), isNull);
      }
    },
  );
}
