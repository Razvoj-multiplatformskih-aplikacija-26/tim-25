import 'models.dart';
import 'result.dart';

final class AuthSession {
  const AuthSession({required this.user, required this.expiresAt});
  final User user;
  final DateTime expiresAt;
}

enum LogoutOutcome { serverReached, localOnly }

abstract interface class AuthRepository {
  Future<Result<AuthSession?>> restore();
  Future<Result<AuthSession>> login(String username, String password);
  Future<Result<LogoutOutcome>> logout();
  Future<void> forget();
}

abstract interface class SessionStorage {
  Future<String?> read();
  Future<void> write(String token);
  Future<void> clear();
}

abstract interface class OfflineSessionStorage implements SessionStorage {
  Future<AuthSession?> readSession();
  Future<void> writeSession(String token, AuthSession session);
}
