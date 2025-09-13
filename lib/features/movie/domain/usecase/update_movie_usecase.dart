import 'package:charsoo_movie_admin/core/error/failures.dart';
import 'package:charsoo_movie_admin/features/movie/domain/entity/movie.dart';
import 'package:charsoo_movie_admin/features/movie/domain/repository/movie_repository.dart';
import 'package:dartz/dartz.dart';

class UpdateMovieUseCase {
  final MovieRepository repository;

  UpdateMovieUseCase({required this.repository});

  Future<Either<Failure, bool>> call({
    required String id,
    required MovieEntity movie,
  }) {
    return repository.updateMovie(id: id, movie: movie);
  }
}
