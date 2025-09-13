import 'package:charsoo_movie_admin/features/movie/domain/entity/movie.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repository/movie_repository.dart';

class CreateMovieUseCase {
  final MovieRepository repository;

  CreateMovieUseCase(this.repository);

  Future<Either<Failure, void>> call(MovieEntity movie) {
    return repository.createMovie(movie: movie);
  }
}
