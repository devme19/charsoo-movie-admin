import 'dart:typed_data';

import 'package:charsoo_movie_admin/features/movie/data/dto/create_movie_dto.dart';
import 'package:charsoo_movie_admin/features/movie/data/model/actor_model.dart';
import 'package:charsoo_movie_admin/features/movie/data/model/genre_model.dart';
import 'package:charsoo_movie_admin/features/movie/data/model/paginated_movie_response_model.dart';
import 'package:dio/dio.dart';

import '../../../../../core/error/exceptions.dart';
import '../../../../../core/network/api_client.dart';
import '../../../../../core/utils/upload_manager.dart';
import '../../dto/movie_filter_dto.dart';
import '../cancelable_chunked_uploader.dart';
import 'movie_remote_data_source.dart';

class MovieRemoteDataSourceImpl implements MovieRemoteDataSource {
  final ApiClient apiClient;
  final UploadManager uploadManager;

  MovieRemoteDataSourceImpl({
    required this.apiClient,
    required this.uploadManager,
  });

  @override
  Future<PaginatedMovieResponseModel> fetchMovies({
    required MovieFilterDto? filter,
  }) async {
    try {
      print("fetchMovies");
      final response = await apiClient.get(
        '/movies',
        queryParams: filter?.toQueryParameters() ?? {},
      );

      return PaginatedMovieResponseModel.fromJson(response.data);
    } catch (e) {
      print(e);
      throw ServerException('خطا در دریافت لیست فیلم‌ها');
    }
  }

  @override
  Future<void> createMovie({required CreateMovieDto dto}) async {
    try {
      final e = dto.toJson();
      await apiClient.post('/admin/movies', data: e);
    } on ServerException catch (e) {
      throw ServerException(e.message);
    } catch (_) {
      throw ServerException('خطا در ایجاد فیلم');
    }
  }

  @override
  Future<List<GenreModel>> fetchGenres() async {
    final response = await apiClient.get('/movies/genres');
    final List<dynamic> jsonList = response.data;
    return jsonList.map((json) => GenreModel.fromJson(json)).toList();
  }

  @override
  Future<bool> updateMovie({
    required String id,
    required CreateMovieDto dto,
  }) async {
    try {
      final response = await apiClient.patch(
        '/admin/movies/$id',
        data: dto.toJson(),
      );
      if (response.statusCode != 200) {
        throw ServerException('خطا در ویرایش فیلم');
      }
      return true;
    } on DioException catch (e) {
      final message = e.response?.data['message'] ?? 'خطا در ویرایش فیلم';
      throw ServerException(message);
    } catch (e) {
      throw ServerException('خطای ناشناخته در ویرایش فیلم');
    }
  }

  @override
  Future<bool> deleteMovie({required String id}) async {
    try {
      final response = await apiClient.delete('/movies/$id');
      if (response.statusCode != 200) {
        throw ServerException('خطا در حذف فیلم');
      }
      return true;
    } on DioException catch (e) {
      final message = e.response?.data['message'] ?? 'خطا در حذف فیلم';
      throw ServerException(message);
    } catch (e) {
      throw ServerException('خطای ناشناخته در حذف فیلم');
    }
  }

  @override
  Future<List<ActorModel>> getActors({required String filter}) async {
    try {
      final response = await apiClient.get(
        '/actors',
        queryParams: {'name': filter},
      );

      final List<dynamic> data = response.data;

      return data.map((json) => ActorModel.fromJson(json)).toList();
    } catch (e) {
      throw ServerException('خطا در دریافت لیست بازیگران');
    }
  }

  @override
  cancelUpload(String uploadId) {
    uploadManager.cancel(uploadId);
  }

  @override
  pauseUpload(String uploadId) {
    uploadManager.pause(uploadId);
  }

  @override
  resumeUpload(String uploadId) {
    uploadManager.resume(uploadId);
  }

  @override
  Future<Map<String, dynamic>> uploadFile({
    required String uploadId,
    String? filePath,
    Uint8List? fileBytes,
    required CreateMovieDto dto,
    onProgress,
  }) async {
    try {
      print("Upload ....");
      final uploader = CancelableChunkedUploader(apiClient: apiClient);
      final result = await uploadManager.addUpload(
        id: uploadId,
        uploader: uploader,
        filePath: filePath,
        fileBytes: fileBytes,
        movieData: dto,
        onProgress: onProgress,
      );

      return result;
    } catch (e) {
      throw ServerException('خطای ناشناخته در آپلود فایل: $e');
    }
  }
}
