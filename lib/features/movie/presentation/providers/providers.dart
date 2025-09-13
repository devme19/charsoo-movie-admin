import 'package:charsoo_movie_admin/features/movie/data/datasources/local_data_source/movie_local_data_source.dart';
import 'package:charsoo_movie_admin/features/movie/domain/usecase/delete_movie_usecase.dart';
import 'package:charsoo_movie_admin/features/movie/domain/usecase/get_actors_usecase.dart';
import 'package:charsoo_movie_admin/features/movie/domain/usecase/get_genres_usecase.dart';
import 'package:charsoo_movie_admin/features/movie/domain/usecase/update_movie_usecase.dart';
import 'package:charsoo_movie_admin/features/movie/domain/usecase/upload_movie_usecase.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/core_providers.dart';
import '../../../../core/utils/upload_manager.dart';
import '../../data/datasources/local_data_source/movie_local_data_source_impl.dart';
import '../../data/datasources/remote_data_source/movie_remote_data_source.dart';
import '../../data/datasources/remote_data_source/movie_remote_data_source_impl.dart';
import '../../domain/repository/movie_repository.dart';
import '../../domain/repository/movie_repository_impl.dart';
import '../../domain/usecase/create_movie_usecase.dart';
import '../../domain/usecase/fetch_movies_usecase.dart';

final movieRemoteDataSourceProvider = Provider<MovieRemoteDataSource>((ref) {
  final apiClient = ref.read(apiClientProvider);
  final uploadManager = UploadManager();
  return MovieRemoteDataSourceImpl(
    apiClient: apiClient,
    uploadManager: uploadManager,
  );
});
final movieLocalDataSourceProvider = Provider<MovieLocalDataSource>((ref) {
  return MovieLocalDataSourceImpl();
});

final movieRepositoryProvider = Provider<MovieRepository>((ref) {
  final remoteDataSource = ref.read(movieRemoteDataSourceProvider);
  final localDataSource = ref.read(movieLocalDataSourceProvider);
  return MovieRepositoryImpl(remoteDataSource, localDataSource);
});

final fetchMoviesUseCaseProvider = Provider<FetchMoviesUseCase>((ref) {
  final repo = ref.read(movieRepositoryProvider);
  return FetchMoviesUseCase(repo);
});
final createMovieUseCaseProvider = Provider<CreateMovieUseCase>((ref) {
  final repository = ref.read(movieRepositoryProvider);
  return CreateMovieUseCase(repository);
});
final uploadMovieUseCaseProvider = Provider<UploadMovieUseCase>((ref) {
  final repository = ref.read(movieRepositoryProvider);
  return UploadMovieUseCase(repository);
});
final fetchGenresUseCaseProvider = Provider<GetGenresUseCase>((ref) {
  final repository = ref.read(movieRepositoryProvider);
  return GetGenresUseCase(repository);
});
final updateMovieUseCaseProvider = Provider<UpdateMovieUseCase>((ref) {
  final respository = ref.read(movieRepositoryProvider);
  return UpdateMovieUseCase(repository: respository);
});
final deleteMovieUseCaseProvider = Provider<DeleteMovieUseCase>((ref) {
  final repository = ref.read(movieRepositoryProvider);
  return DeleteMovieUseCase(repository: repository);
});
final getActorsUseCaseProvider = Provider<GetActorsUsecase>((ref) {
  final repository = ref.read(movieRepositoryProvider);
  return GetActorsUsecase(repository);
});
