import 'package:shared_preferences/shared_preferences.dart';
import 'auth_local_data_source.dart';

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  static const _key = 'accessToken';
  final SharedPreferences prefs;

  AuthLocalDataSourceImpl(this.prefs);

  @override
  Future<void> saveToken(String accessToken) async {
    await prefs.setString(_key, accessToken);
  }

  @override
  Future<String?> getToken() async {
    return prefs.getString(_key);
  }

  @override
  Future<void> clearToken() async {
    await prefs.remove(_key);
  }
}
