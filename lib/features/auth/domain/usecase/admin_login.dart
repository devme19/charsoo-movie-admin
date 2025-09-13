import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entity/auth_token.dart';
import '../repository/auth_repository.dart';

class AdminLogin {
  final AuthRepository repository;

  AdminLogin(this.repository);

  Future<Either<Failure, AuthToken>> call({
    required String phoneNumber,
    required String password,
  }) {
    return repository.login(phoneNumber, password);
  }
}
