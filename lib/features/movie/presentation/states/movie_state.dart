import 'package:charsoo_movie_admin/features/movie/domain/entity/movie.dart';

class MovieState {
  final bool isLoading;
  final List<MovieEntity> movies;
  final String? errorMessage;

  const MovieState({
    required this.isLoading,
    required this.movies,
    this.errorMessage,
  });

  factory MovieState.initial() =>
      const MovieState(isLoading: false, movies: []);

  factory MovieState.loading() => const MovieState(isLoading: true, movies: []);

  factory MovieState.success(List<MovieEntity> movies) =>
      MovieState(isLoading: false, movies: movies);

  factory MovieState.error(String message) =>
      MovieState(isLoading: false, movies: [], errorMessage: message);
}
