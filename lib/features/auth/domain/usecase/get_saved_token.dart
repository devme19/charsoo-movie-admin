import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entity/auth_token.dart';
import '../repository/auth_repository.dart';

class GetSavedToken {
  final AuthRepository repository;

  GetSavedToken(this.repository);

  Future<Either<Failure, AuthToken>> call() {
    return repository.getSavedToken();
  }
}
