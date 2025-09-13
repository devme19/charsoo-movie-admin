import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entity/auth_token.dart';

abstract class AuthRepository {
  Future<Either<Failure, AuthToken>> login(String phoneNumber, String password);
  Future<Either<Failure, AuthToken>> getSavedToken();
  Future<void> logout();
}
