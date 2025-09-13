class MovieFilterEntity {
  final String? search;
  final String? genre;
  final int? year;
  final int page;
  final int limit;
  final String? actor;
  final String? director;

  const MovieFilterEntity({
    this.search,
    this.genre,
    this.year,
    this.page = 1,
    this.limit = 10,
    this.actor,
    this.director,
  });

  MovieFilterEntity copyWith({
    String? search,
    String? genre,
    int? year,
    int? page,
    int? limit,
    String? actor,
    String? director,
  }) {
    return MovieFilterEntity(
      search: search ?? this.search,
      genre: genre ?? this.genre,
      year: year ?? this.year,
      page: page ?? this.page,
      limit: limit ?? this.limit,
      actor: actor ?? this.actor,
      director: director ?? this.director,
    );
  }
}
