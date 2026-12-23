import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';

import 'transport.dart';

final class RemoteAuthRepository implements AuthRepository {
  RemoteAuthRepository(this.transport, this.role, {this.storage});
  final RemoteTransport transport;
  final Role role;
  final SessionStorage? storage;

  @override
  Future<Result<AuthSession?>> restore() async {
    try {
      final sessionStorage = storage;
      AuthSession? rememberedSession;
      if (!transport.usesCookies) {
        transport.token = await sessionStorage?.read();
        if (transport.token == null) return const Success(null);
        if (sessionStorage is OfflineSessionStorage) {
          rememberedSession = await sessionStorage.readSession();
          if (rememberedSession != null &&
              !rememberedSession.expiresAt.isAfter(DateTime.now())) {
            await forget();
            return const Failure(SessionExpired());
          }
        }
      }
      final result = await transport.request('GET', sessionPath);
      if (result case Failure(:final error)) {
        if (error is SessionExpired) {
          final hadSession = !transport.usesCookies || transport.hadSession;
          await forget();
          return hadSession
              ? const Failure(SessionExpired())
              : const Success(null);
        }
        if (error is RepositoryUnavailable &&
            rememberedSession != null &&
            canUseApplication(rememberedSession.user, role)) {
          if (!rememberedSession.expiresAt.isAfter(DateTime.now())) {
            await forget();
            return const Failure(SessionExpired());
          }
          return Success(rememberedSession);
        }
        return Failure(error);
      }
      final session = await _accept((result as Success<Json>).value);
      return switch (session) {
        Success(:final value) => Success(value),
        Failure(:final error) => Failure(error),
      };
    } catch (_) {
      return const Failure(RepositoryUnavailable());
    }
  }

  @override
  Future<Result<AuthSession>> login(String username, String password) async {
    final result = await transport.request(
      'POST',
      loginPath,
      body: LoginDto(
        username: username,
        password: password,
        role: role.name,
      ).toJson(),
    );
    return switch (result) {
      Success(:final value) => _accept(value),
      Failure(:final error) => Failure(error),
    };
  }

  Future<Result<AuthSession>> _accept(Json value) async {
    try {
      final dto = SessionDto.fromJson(value);
      final user = userFromDto(dto.user);
      if (!canUseApplication(user, role))
        return const Failure(WrongApplication());
      final expires = DateTime.parse(dto.expiresAt);
      if (!expires.isAfter(DateTime.now())) {
        await forget();
        return const Failure(SessionExpired());
      }
      final session = AuthSession(user: user, expiresAt: expires);
      transport.csrf = dto.csrf;
      if (transport.usesCookies) {
        transport.markSession(true);
      } else {
        final token = dto.token;
        final sessionStorage = storage;
        if (token == null || sessionStorage == null) {
          return const Failure(RepositoryUnavailable());
        }
        transport.token = token;
        if (sessionStorage is OfflineSessionStorage) {
          await sessionStorage.writeSession(token, session);
        } else {
          await sessionStorage.write(token);
        }
      }
      return Success(session);
    } catch (_) {
      return const Failure(RepositoryUnavailable());
    }
  }

  @override
  Future<Result<LogoutOutcome>> logout() async {
    final result = await transport.request('POST', logoutPath, body: const {});
    final localOnly =
        result is Failure<Json> &&
        result.error is RepositoryUnavailable &&
        storage is OfflineSessionStorage;
    if (result case Failure(:final error)
        when error is! SessionExpired && !localOnly) {
      return Failure(error);
    }
    await forget();
    return Success(
      localOnly ? LogoutOutcome.localOnly : LogoutOutcome.serverReached,
    );
  }

  @override
  Future<void> forget() async {
    transport.token = null;
    transport.csrf = null;
    transport.markSession(false);
    await storage?.clear();
  }
}
