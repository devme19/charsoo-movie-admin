import 'package:charsoo_movie_admin/features/movie/domain/entity/paginated_movie_response_entity.dart';

import 'movie_model.dart';

class PaginatedMovieResponseModel extends PaginatedMovieResponseEntity {
  PaginatedMovieResponseModel({
    required super.data,
    required super.total,
    required super.page,
    required super.limit,
  });

  factory PaginatedMovieResponseModel.fromJson(Map<String, dynamic> json) {
    return PaginatedMovieResponseModel(
      data: (json['data'] as List)
          .map((movieJson) => MovieModel.fromJson(movieJson))
          .toList(),
      total: json['total'] is int
          ? json['total']
          : int.parse(json['total'].toString()),
      page: int.parse(json['page'].toString()),
      limit: int.parse(json['limit'].toString()),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'data': data.map((movie) => (movie as MovieModel).toJson()).toList(),
      'total': total,
      'page': page,
      'limit': limit,
    };
  }

  factory PaginatedMovieResponseModel.fromEntity(
    PaginatedMovieResponseEntity entity,
  ) {
    return PaginatedMovieResponseModel(
      data: entity.data.map((e) => MovieModel.fromEntity(e)).toList(),
      total: entity.total,
      page: entity.page,
      limit: entity.limit,
    );
  }

  PaginatedMovieResponseModel toEntity() {
    return PaginatedMovieResponseModel(
      data: data.map((e) => (e as MovieModel).toEntity()).toList(),
      total: total,
      page: page,
      limit: limit,
    );
  }
}
