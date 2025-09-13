import 'package:charsoo_movie_admin/features/movie/domain/entity/movie_filter_entity.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entity/paginated_movie_response_entity.dart';
import '../repository/movie_repository.dart';

class FetchMoviesUseCase {
  final MovieRepository repository;

  FetchMoviesUseCase(this.repository);

  Future<Either<Failure, PaginatedMovieResponseEntity>> call(
    MovieFilterEntity? filter,
  ) {
    return repository.fetchMovies(filter: filter);
  }
}
