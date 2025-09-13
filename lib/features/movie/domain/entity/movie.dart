import 'actor_entity.dart';

class MovieEntity {
  final String? id;
  final String? title;
  final String? description;
  final String? director;
  final List<ActorEntity>? actors;
  final int? releaseYear;
  final List<String>? genres;
  final int? viewsCount;
  final String? videoUrl;
  final String? thumbnailUrl; // لینک عکس
  final bool? isPremium;
  final List<String>? countries;
  final int? durationMinutes;
  final List<String>? cast;
  final List<String>? tags;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const MovieEntity({
    this.id,
    this.title,
    this.description,
    this.director,
    this.actors,
    this.releaseYear,
    this.genres,
    this.viewsCount,
    this.videoUrl,
    this.thumbnailUrl,
    this.isPremium,
    this.countries,
    this.durationMinutes,
    this.cast,
    this.tags,
    this.createdAt,
    this.updatedAt,
  });
}
