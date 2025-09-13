import 'package:dartz/dartz.dart';
import '../../domain/entity/genre.dart';
import '../../domain/repository/movie_repository.dart';
import '../../../../core/error/failures.dart';

class GetGenresUseCase {
  final MovieRepository repository;

  GetGenresUseCase(this.repository);

  Future<Either<Failure, List<Genre>>> call() {
    return repository.fetchGenres();
  }
}
