import 'package:charsoo_movie_admin/core/error/failures.dart';
import 'package:charsoo_movie_admin/features/movie/domain/repository/movie_repository.dart';
import 'package:dartz/dartz.dart';

class DeleteMovieUseCase {
  final MovieRepository repository;

  DeleteMovieUseCase({required this.repository});

  Future<Either<Failure, bool>> call({required String id}) {
    return repository.deleteMovie(id);
  }
}
