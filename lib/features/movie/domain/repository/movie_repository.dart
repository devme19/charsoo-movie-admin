import 'dart:typed_data';

import 'package:charsoo_movie_admin/features/movie/domain/entity/actor_entity.dart';
import 'package:charsoo_movie_admin/features/movie/domain/entity/movie.dart';
import 'package:charsoo_movie_admin/features/movie/domain/entity/movie_filter_entity.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entity/genre.dart';
import '../entity/movie_upload.dart';
import '../entity/paginated_movie_response_entity.dart';

abstract class MovieRepository {
  Future<Either<Failure, PaginatedMovieResponseEntity>> fetchMovies({
    MovieFilterEntity? filter,
  });
  Future<Either<Failure, void>> createMovie({required MovieEntity movie});
  Future<Either<Failure, bool>> updateMovie({
    required String id,
    required MovieEntity movie,
  });
  Future<Either<Failure, List<Genre>>> fetchGenres();
  Future<Either<Failure, void>> cacheGenres(List<Genre> genres);
  Future<Either<Failure, bool>> deleteMovie(String id);
  Future<Either<Failure, List<ActorEntity>>> getActors(String name);

  Future<Either<Failure, void>> uploadMovie({
    required String uploadId,
    String? filePath,
    Uint8List? fileBytes,
    required MovieEntity movie,
    void Function(double progress)? onProgress,
  });

  void pauseUpload(String uploadId);
  void resumeUpload(String uploadId);
  void cancelUpload(String uploadId);
}
