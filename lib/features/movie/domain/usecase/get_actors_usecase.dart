import 'package:charsoo_movie_admin/features/movie/domain/entity/actor_entity.dart';
import 'package:charsoo_movie_admin/features/movie/domain/repository/movie_repository.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';

class GetActorsUsecase {
  final MovieRepository repository;

  GetActorsUsecase(this.repository);
  Future<Either<Failure, List<ActorEntity>>> call(String name) {
    return repository.getActors(name);
  }
}
