import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entity/movie.dart';
import '../../domain/entity/movie_upload.dart';
import '../../domain/entity/movie_filter_entity.dart';
import '../../domain/entity/paginated_movie_response_entity.dart';
import '../../domain/entity/actor_entity.dart';
import '../../domain/entity/genre.dart';
import '../../domain/usecase/fetch_movies_usecase.dart';
import '../../domain/usecase/get_actors_usecase.dart';
import '../../domain/usecase/get_genres_usecase.dart';
import '../../domain/usecase/update_movie_usecase.dart';
import '../../domain/usecase/delete_movie_usecase.dart';
import '../../domain/usecase/upload_movie_usecase.dart';
import '../providers/providers.dart';

class UploadState {
  final bool isLoading;
  final double progress;
  final bool isCompleted;
  final String? error;

  UploadState({
    this.isLoading = false,
    this.progress = 0.0,
    this.isCompleted = false,
    this.error,
  });

  UploadState copyWith({
    bool? isLoading,
    double? progress,
    bool? isCompleted,
    String? error,
  }) {
    return UploadState(
      isLoading: isLoading ?? this.isLoading,
      progress: progress ?? this.progress,
      isCompleted: isCompleted ?? this.isCompleted,
      error: error,
    );
  }
}

final movieControllerProvider =
    AsyncNotifierProvider<MovieController, PaginatedMovieResponseEntity>(
      () => MovieController(),
    );

final genresProvider = StateProvider<List<Genre>>((ref) => []);
final uploadStatesProvider = StateProvider<Map<String, UploadState>>(
  (ref) => {},
);

class MovieController extends AsyncNotifier<PaginatedMovieResponseEntity> {
  late final FetchMoviesUseCase _fetchMovies;
  late final GetGenresUseCase _fetchGenresUseCase;
  late final UpdateMovieUseCase _updateMovie;
  late final DeleteMovieUseCase _deleteMovie;
  late final GetActorsUsecase _getActorsUseCase;
  late final UploadMovieUseCase _uploadMovieUseCase;

  final Map<String, String> genresMap = {};

  @override
  Future<PaginatedMovieResponseEntity> build() async {
    _fetchMovies = ref.read(fetchMoviesUseCaseProvider);
    _updateMovie = ref.read(updateMovieUseCaseProvider);
    _deleteMovie = ref.read(deleteMovieUseCaseProvider);
    _fetchGenresUseCase = ref.read(fetchGenresUseCaseProvider);
    _getActorsUseCase = ref.read(getActorsUseCaseProvider);
    _uploadMovieUseCase = ref.read(uploadMovieUseCaseProvider);

    await _loadGenres();
    return _loadMovies(MovieFilterEntity(page: 1, limit: 10));
  }

  Future<void> _loadGenres() async {
    final result = await _fetchGenresUseCase();
    result.fold(
      (failure) => throw AsyncError(failure.message, StackTrace.current),
      (genres) {
        genresMap.clear();
        for (var g in genres) {
          genresMap[g.key] = g.label;
        }
      },
    );
  }

  Future<PaginatedMovieResponseEntity> _loadMovies(
    MovieFilterEntity filter,
  ) async {
    final result = await _fetchMovies(filter);

    return result.fold(
      (failure) => throw AsyncError(failure.message, StackTrace.current),
      (data) => data,
    );
  }

  Future<void> fetchMovies(MovieFilterEntity filter) async {
    state = const AsyncLoading();
    try {
      final data = await _loadMovies(filter);
      state = AsyncData(data);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> updateMovie(String id, MovieEntity movie) async {
    final result = await _updateMovie(id: id, movie: movie);
    result.fold(
      (failure) => throw AsyncError(failure.message, StackTrace.current),
      (_) async {
        await fetchMovies(MovieFilterEntity(page: 1, limit: 10));
      },
    );
  }

  Future<bool> deleteMovie(String id) async {
    final result = await _deleteMovie(id: id);
    return result.fold((failure) => false, (_) {
      state.whenData((currentData) {
        final updatedList = currentData.data.where((m) => m.id != id).toList();
        state = AsyncData(
          currentData.copyWith(data: updatedList, total: currentData.total - 1),
        );
      });
      return true;
    });
  }

  Future<List<ActorEntity>> getActors({required String filter}) async {
    final result = await _getActorsUseCase(filter);
    return result.fold((failure) => [], (actors) => actors);
  }

  void _updateUploadState(String uploadId, UploadState state) {
    final map = Map<String, UploadState>.from(ref.read(uploadStatesProvider));
    map[uploadId] = state;
    ref.read(uploadStatesProvider.notifier).state = map;
  }

  Future<void> uploadMovie({
    required MovieEntity movie,
    String? filePath, // موبایل/دسکتاپ
    Uint8List? fileBytes, // وب
  }) async {
    if (kIsWeb && fileBytes == null) {
      throw Exception('fileBytes is required on Web');
    }
    if (!kIsWeb && filePath == null) {
      throw Exception('filePath is required on mobile/desktop');
    }

    final uploadId = DateTime.now().millisecondsSinceEpoch.toString();
    _updateUploadState(uploadId, UploadState(isLoading: true, progress: 0.0));

    final result = await _uploadMovieUseCase(
      uploadId: uploadId,
      filePath: filePath,
      fileBytes: fileBytes, // اضافه شد
      movie: movie,
      onProgress: (progress) {
        print('progress: $progress');
        _updateUploadState(
          uploadId,
          UploadState(isLoading: true, progress: progress),
        );
      },
    );

    result.fold(
      (failure) => _updateUploadState(
        uploadId,
        UploadState(isLoading: false, progress: 0, error: failure.message),
      ),
      (_) => _updateUploadState(
        uploadId,
        UploadState(isLoading: false, progress: 1.0, isCompleted: true),
      ),
    );
  }

  void pauseUpload(String uploadId) => _uploadMovieUseCase.pause(uploadId);
  void resumeUpload(String uploadId) => _uploadMovieUseCase.resume(uploadId);
  void cancelUpload(String uploadId) {
    _uploadMovieUseCase.cancel(uploadId);
    _updateUploadState(
      uploadId,
      UploadState(isLoading: false, progress: 0, isCompleted: false),
    );
  }
}
