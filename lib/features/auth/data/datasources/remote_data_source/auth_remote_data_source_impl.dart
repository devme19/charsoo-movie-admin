import '../../../../../core/network/api_client.dart';
import '../../model/auth_token_model.dart';
import 'auth_remote_data_source.dart';

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient apiClient;

  AuthRemoteDataSourceImpl(this.apiClient);

  @override
  Future<AuthTokenModel> login({
    required String phoneNumber,
    required String password,
  }) async {
    final response = await apiClient.post(
      '/auth/login-admin',
      data: {'phoneNumber': phoneNumber, 'password': password},
    );
    return AuthTokenModel.fromJson(response.data);
  }
}
