import '../../domain/entity/movie_filter_entity.dart';

class MovieFilterDto {
  final String? search;
  final String? genre;
  final int? year;
  final int page;
  final int limit;
  final String? actor;
  final String? director;

  MovieFilterDto({
    this.search,
    this.genre,
    this.year,
    this.page = 1,
    this.limit = 10,
    this.actor,
    this.director,
  });

  Map<String, dynamic> toQueryParameters() {
    final Map<String, dynamic> query = {
      'page': page.toString(),
      'limit': limit.toString(),
    };

    if (search != null && search!.isNotEmpty) query['search'] = search!;
    if (genre != null && genre!.isNotEmpty) query['genre'] = genre!;
    if (year != null) query['year'] = year.toString();
    if (actor != null && actor!.isNotEmpty) query['actor'] = actor!;
    if (director != null && director!.isNotEmpty) query['director'] = director!;

    return query;
  }

  factory MovieFilterDto.fromEntity(MovieFilterEntity entity) {
    return MovieFilterDto(
      search: entity.search,
      genre: entity.genre,
      year: entity.year,
      page: entity.page,
      limit: entity.limit,
      actor: entity.actor,
      director: entity.director,
    );
  }
}
