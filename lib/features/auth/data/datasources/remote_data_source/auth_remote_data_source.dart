import '../../model/auth_token_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthTokenModel> login({
    required String phoneNumber,
    required String password,
  });
}
