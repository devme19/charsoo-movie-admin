import 'dart:typed_data';

import 'package:charsoo_movie_admin/features/movie/data/dto/create_movie_dto.dart';
import 'package:charsoo_movie_admin/features/movie/data/dto/movie_filter_dto.dart';
import 'package:charsoo_movie_admin/features/movie/domain/entity/actor_entity.dart';
import 'package:charsoo_movie_admin/features/movie/domain/entity/movie.dart';
import 'package:charsoo_movie_admin/features/movie/domain/entity/movie_filter_entity.dart';
import 'package:charsoo_movie_admin/features/movie/domain/entity/movie_upload.dart';
import 'package:charsoo_movie_admin/features/movie/domain/entity/paginated_movie_response_entity.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../data/datasources/local_data_source/movie_local_data_source.dart';
import '../../data/datasources/remote_data_source/movie_remote_data_source.dart';
import '../../data/model/genre_model.dart';
import '../../domain/repository/movie_repository.dart';
import '../entity/genre.dart';

class MovieRepositoryImpl implements MovieRepository {
  final MovieRemoteDataSource remoteDataSource;
  final MovieLocalDataSource localDataSource;

  MovieRepositoryImpl(this.remoteDataSource, this.localDataSource);

  @override
  Future<Either<Failure, PaginatedMovieResponseEntity>> fetchMovies({
    MovieFilterEntity? filter,
  }) async {
    try {
      final result = await remoteDataSource.fetchMovies(
        filter: MovieFilterDto.fromEntity(filter!),
      );
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return Left(ServerFailure('خطای ناشناخته هنگام دریافت فیلم‌ها'));
    }
  }

  @override
  Future<Either<Failure, void>> createMovie({
    required MovieEntity movie,
  }) async {
    try {
      await remoteDataSource.createMovie(dto: CreateMovieDto.fromEntity(movie));
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return Left(ServerFailure('خطای ناشناخته هنگام ایجاد فیلم'));
    }
  }

  @override
  Future<Either<Failure, List<Genre>>> fetchGenres() async {
    try {
      final cachedModels = await localDataSource.getCachedGenres();

      if (cachedModels != null && cachedModels.isNotEmpty) {
        // تبدیل مدل‌ها به انتیتی و برگشت کش
        final cachedGenres = cachedModels
            .map((model) => model.toEntity())
            .toList();
        return Right(cachedGenres);
      } else {
        // اگر کش نبود، گرفتن از سرور
        final remoteGenres = await remoteDataSource.fetchGenres();

        // ذخیره در کش
        await localDataSource.cacheGenres(
          remoteGenres.map((e) => GenreModel.fromEntity(e)).toList(),
        );

        return Right(remoteGenres);
      }
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return Left(ServerFailure('خطای ناشناخته هنگام دریافت ژانرها'));
    }
  }

  @override
  Future<Either<Failure, void>> cacheGenres(List<Genre> genres) async {
    try {
      final genreModels = genres
          .map((genre) => GenreModel.fromEntity(genre))
          .toList();
      await localDataSource.cacheGenres(genreModels);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('خطا در ذخیره‌سازی ژانرها'));
    }
  }

  @override
  Future<Either<Failure, bool>> updateMovie({
    required String id,
    required MovieEntity movie,
  }) async {
    try {
      final bool result = await remoteDataSource.updateMovie(
        id: id,
        dto: CreateMovieDto.fromEntity(movie),
      );
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('خطای ناشناخته در ویرایش فیلم'));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteMovie(String id) async {
    try {
      final bool result = await remoteDataSource.deleteMovie(id: id);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('خطای ناشناخته در حذف فیلم'));
    }
  }

  @override
  Future<Either<Failure, List<ActorEntity>>> getActors(String name) async {
    try {
      final result = await remoteDataSource.getActors(filter: name);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return Left(ServerFailure('خطای ناشناخته هنگام دریافت بازیگران'));
    }
  }

  @override
  void cancelUpload(String uploadId) {
    remoteDataSource.cancelUpload(uploadId);
  }

  @override
  void pauseUpload(String uploadId) {
    remoteDataSource.pauseUpload(uploadId);
  }

  @override
  void resumeUpload(String uploadId) {
    remoteDataSource.resumeUpload(uploadId);
  }

  @override
  Future<Either<Failure, void>> uploadMovie({
    required String uploadId,
    String? filePath,
    Uint8List? fileBytes,
    required MovieEntity movie,
    onProgress,
  }) async {
    try {
      if (kIsWeb && fileBytes == null) {
        throw Exception('fileBytes is required on Web');
      }
      if (!kIsWeb && filePath == null) {
        throw Exception('filePath is required on mobile/desktop');
      }

      final dto = CreateMovieDto.fromEntity(movie);

      final result = await remoteDataSource.uploadFile(
        uploadId: uploadId,
        filePath: filePath,
        fileBytes: fileBytes, // اضافه شد
        dto: dto,
        onProgress: onProgress,
      );
    } on ServerException catch (e) {
      print(e.message);
      return Left(ServerFailure(e.message));
    } catch (e) {
      print(e);
      return Left(ServerFailure('خطای ناشناخته هنگام آپلود فیلم: $e'));
    }
    throw UnimplementedError();
  }
}
