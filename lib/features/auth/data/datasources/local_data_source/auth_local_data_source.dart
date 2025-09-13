abstract class AuthLocalDataSource {
  Future<void> saveToken(String accessToken);
  Future<String?> getToken();
  Future<void> clearToken();
}
