import 'dart:typed_data';

import 'package:charsoo_movie_admin/features/movie/data/model/actor_model.dart';

import '../../dto/create_movie_dto.dart';
import '../../dto/movie_filter_dto.dart';
import '../../model/genre_model.dart';
import '../../model/paginated_movie_response_model.dart';

abstract class MovieRemoteDataSource {
  Future<PaginatedMovieResponseModel> fetchMovies({
    required MovieFilterDto? filter,
  });
  Future<void> createMovie({required CreateMovieDto dto});
  Future<bool> updateMovie({required String id, required CreateMovieDto dto});
  Future<List<GenreModel>> fetchGenres();
  Future<bool> deleteMovie({required String id});
  Future<List<ActorModel>> getActors({required String filter});

  Future<Map<String, dynamic>> uploadFile({
    required String uploadId,
    String? filePath,
    Uint8List? fileBytes,
    required CreateMovieDto dto,
    void Function(double progress)? onProgress,
  });
  pauseUpload(String uploadId);
  resumeUpload(String uploadId);
  cancelUpload(String uploadId);
}
