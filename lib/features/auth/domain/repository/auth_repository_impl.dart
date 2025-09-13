import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../data/datasources/local_data_source/auth_local_data_source.dart';
import '../../data/datasources/remote_data_source/auth_remote_data_source.dart';
import '../entity/auth_token.dart';
import 'auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remote;
  final AuthLocalDataSource local;

  AuthRepositoryImpl(this.remote, this.local);

  @override
  Future<Either<Failure, AuthToken>> login(
    String phoneNumber,
    String password,
  ) async {
    try {
      final token = await remote.login(
        phoneNumber: phoneNumber,
        password: password,
      );
      await local.saveToken(token.accessToken);
      return Right(token);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(UnknownFailure('Unexpected error'));
    }
  }

  @override
  Future<Either<Failure, AuthToken>> getSavedToken() async {
    try {
      final token = await local.getToken();
      if (token == null) return const Left(CacheFailure('No token found'));
      return Right(AuthToken(accessToken: token));
    } catch (_) {
      return const Left(CacheFailure('Failed to read token'));
    }
  }

  @override
  Future<void> logout() async {
    await local.clearToken();
  }
}
