import '../../domain/entity/auth_token.dart';

class AuthTokenModel extends AuthToken {
  const AuthTokenModel({required super.accessToken});

  factory AuthTokenModel.fromJson(Map<String, dynamic> json) {
    return AuthTokenModel(accessToken: json['accessToken']);
  }
}
