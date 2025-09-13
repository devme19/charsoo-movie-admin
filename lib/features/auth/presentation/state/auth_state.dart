import '../../domain/entity/auth_token.dart';

class AuthState {
  final bool isLoading;
  final AuthToken? token;
  final String? errorMessage;

  const AuthState({required this.isLoading, this.token, this.errorMessage});

  factory AuthState.initial() {
    return const AuthState(isLoading: false);
  }

  factory AuthState.loading() {
    return const AuthState(isLoading: true);
  }

  factory AuthState.success(AuthToken token) {
    return AuthState(isLoading: false, token: token);
  }

  factory AuthState.error(String message) {
    return AuthState(isLoading: false, errorMessage: message);
  }

  bool get isAuthenticated => token != null;
}
