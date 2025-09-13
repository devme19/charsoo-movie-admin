import 'dart:convert';

import 'package:charsoo_movie_admin/features/movie/data/datasources/local_data_source/movie_local_data_source.dart';
import 'package:charsoo_movie_admin/features/movie/data/model/genre_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MovieLocalDataSourceImpl implements MovieLocalDataSource {
  static const _genresKey = 'cached_genres';
  @override
  Future<void> cacheGenres(List<GenreModel> genres) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(genres.map((g) => g.toJson()).toList());
    await prefs.setString(_genresKey, jsonString);
  }

  @override
  Future<List<GenreModel>?> getCachedGenres() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_genresKey);
    if (jsonString == null) return null;
    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((json) => GenreModel.fromJson(json)).toList();
  }
}
