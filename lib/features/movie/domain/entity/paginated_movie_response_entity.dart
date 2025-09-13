import '../../data/model/movie_model.dart';
import '../../data/model/paginated_movie_response_model.dart';
import 'movie.dart';

class PaginatedMovieResponseEntity {
  final List<MovieEntity> data;
  final int total;
  final int page;
  final int limit;

  const PaginatedMovieResponseEntity({
    required this.data,
    required this.total,
    required this.page,
    required this.limit,
  });

  PaginatedMovieResponseEntity copyWith({
    List<MovieEntity>? data,
    int? total,
    int? page,
    int? limit,
  }) {
    return PaginatedMovieResponseEntity(
      data: data ?? this.data,
      total: total ?? this.total,
      page: page ?? this.page,
      limit: limit ?? this.limit,
    );
  }

  factory PaginatedMovieResponseEntity.fromJson(Map<String, dynamic> json) {
    return PaginatedMovieResponseEntity(
      data: (json['data'] as List)
          .map((movieJson) => MovieModel.fromJson(movieJson).toEntity())
          .toList(),
      total: json['total'] is int
          ? json['total']
          : int.parse(json['total'].toString()),
      page: int.parse(json['page'].toString()),
      limit: int.parse(json['limit'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': data
          .map((movie) => MovieModel.fromEntity(movie).toJson())
          .toList(),
      'total': total,
      'page': page,
      'limit': limit,
    };
  }

  factory PaginatedMovieResponseEntity.fromModel(
    PaginatedMovieResponseModel model,
  ) {
    return PaginatedMovieResponseEntity(
      data: model.data,
      total: model.total,
      page: model.page,
      limit: model.limit,
    );
  }
}
