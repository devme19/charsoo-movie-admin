import '../../domain/entity/movie.dart';
import 'actor_model.dart';

class MovieModel extends MovieEntity {
  MovieModel({
    required super.id,
    required super.title,
    required super.description,
    required super.director,
    required super.actors,
    required super.releaseYear,
    required super.genres,
    required super.viewsCount,
    required super.videoUrl,
    required super.thumbnailUrl,
    required super.isPremium,
    required super.durationMinutes,
    required super.countries,
    required super.createdAt,
    required super.updatedAt,
  });

  factory MovieModel.fromJson(Map<String, dynamic> json) {
    return MovieModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      director: json['director'],
      releaseYear: json['releaseYear'],
      durationMinutes: json['durationMinutes'],
      genres: List<String>.from(json['genres']),
      actors: (json['actors'] as List)
          .map((a) => ActorModel.fromJson(a))
          .toList(),
      viewsCount: json['viewsCount'],
      videoUrl: json['videoUrl'],
      thumbnailUrl: json['thumbnailUrl'],
      isPremium: json['isPremium'],
      countries: json['countries'] != null
          ? List<String>.from(json['countries'])
          : [],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'director': director,
      'releaseYear': releaseYear,
      'genres': genres,
      'actors': actors!.map((a) => (a as ActorModel).toJson()).toList(),
      'viewsCount': viewsCount,
      'videoUrl': videoUrl,
      'thumbnailUrl': thumbnailUrl,
      'isPremium': isPremium,
      'countries': countries,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory MovieModel.fromEntity(MovieEntity entity) {
    return MovieModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      director: entity.director,
      releaseYear: entity.releaseYear,
      genres: entity.genres,
      actors: entity.actors!.map((a) => ActorModel.fromEntity(a)).toList(),
      viewsCount: entity.viewsCount,
      videoUrl: entity.videoUrl,
      thumbnailUrl: entity.thumbnailUrl,
      isPremium: entity.isPremium,
      countries: entity.countries,
      durationMinutes: entity.durationMinutes,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  MovieEntity toEntity() {
    return MovieEntity(
      id: id,
      title: title,
      description: description,
      director: director,
      releaseYear: releaseYear,
      genres: genres,
      actors: actors!.map((a) => (a as ActorModel).toEntity()).toList(),
      viewsCount: viewsCount,
      videoUrl: videoUrl,
      thumbnailUrl: thumbnailUrl,
      isPremium: isPremium,
      countries: countries,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
