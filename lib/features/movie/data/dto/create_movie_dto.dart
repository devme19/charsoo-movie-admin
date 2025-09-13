import 'package:charsoo_movie_admin/features/movie/data/model/actor_model.dart';
import 'package:charsoo_movie_admin/features/movie/domain/entity/movie.dart';

class CreateMovieDto {
  final String title;
  final String? description;
  final String? director;
  final int releaseYear;
  final List<String> genres;
  final List<ActorModel>? actors;
  final String? thumbnailUrl;
  final String? videoUrl;
  final List<String>? cast;
  final List<String>? countries;
  final int? durationMinutes;
  final List<String>? tags;
  final bool? isPremium;

  CreateMovieDto({
    required this.title,
    required this.releaseYear,
    required this.genres,
    this.description,
    this.director,
    this.actors,
    this.thumbnailUrl,
    this.videoUrl,
    this.cast,
    this.countries,
    this.durationMinutes,
    this.tags,
    this.isPremium,
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'director': director,
    'releaseYear': releaseYear,
    'genres': genres,
    'actors': actors,
    'thumbnailUrl': thumbnailUrl,
    'videoUrl': videoUrl,
    'cast': cast,
    'countries': countries,
    'durationMinutes': durationMinutes,
    'tags': tags,
    'isPremium': isPremium,
  };
  factory CreateMovieDto.fromEntity(MovieEntity entity) {
    return CreateMovieDto(
      title: entity.title!,
      description: entity.description,
      director: entity.director,
      releaseYear: entity.releaseYear ?? 0,
      genres: entity.genres!,
      actors: entity.actors?.map((a) => ActorModel.fromEntity(a)).toList(),
      thumbnailUrl: entity.thumbnailUrl,
      videoUrl: entity.videoUrl,
      cast: entity.cast,
      countries: entity.countries,
      durationMinutes: entity.durationMinutes,
      tags: entity.tags,
      isPremium: entity.isPremium,
    );
  }
}
