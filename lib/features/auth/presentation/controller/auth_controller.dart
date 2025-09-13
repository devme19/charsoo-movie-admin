import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failures.dart';

import '../../domain/usecase/admin_login.dart';
import '../../domain/usecase/get_saved_token.dart';
import '../../domain/usecase/logout.dart';
import '../providers/providers.dart';
import '../state/auth_state.dart';

final authControllerProvider = AsyncNotifierProvider<AuthController, AuthState>(
  () => AuthController(),
);

class AuthController extends AsyncNotifier<AuthState> {
  late AdminLogin _adminLogin;
  late GetSavedToken _getSavedToken;
  late Logout _logout;

  @override
  Future<AuthState> build() async {
    _adminLogin = ref.read(adminLoginProvider);
    _getSavedToken = ref.read(getSavedTokenProvider);
    _logout = ref.read(logoutProvider);

    final result = await _getSavedToken();
    return result.fold(
      (failure) => AuthState.initial(),
      (token) => AuthState.success(token),
    );
  }

  Future<void> login({
    required String phoneNumber,
    required String password,
  }) async {
    state = AsyncData(AuthState.loading());

    final result = await _adminLogin(
      phoneNumber: phoneNumber,
      password: password,
    );

    result.fold(
      (failure) {
        state = AsyncData(AuthState.error(_mapFailureToMessage(failure)));
      },
      (token) {
        state = AsyncData(AuthState.success(token));
      },
    );
  }

  Future<void> logout() async {
    await _logout();
    state = AsyncData(AuthState.initial());
  }

  String _mapFailureToMessage(Failure failure) {
    if (failure is ServerFailure) {
      return 'خطای سرور: ${failure.message}';
    } else if (failure is CacheFailure) {
      return 'خطای حافظه کش: ${failure.message}';
    } else {
      return 'خطای ناشناخته';
    }
  }
}
