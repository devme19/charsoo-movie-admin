import '../../model/genre_model.dart';

abstract class MovieLocalDataSource {
  Future<void> cacheGenres(List<GenreModel> genres);
  Future<List<GenreModel>?> getCachedGenres();
}
