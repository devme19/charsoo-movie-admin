import '../../domain/entity/genre.dart';

class GenreModel extends Genre {
  GenreModel({required super.key, required super.label});

  factory GenreModel.fromJson(Map<String, dynamic> json) {
    return GenreModel(key: json['key'], label: json['label']);
  }

  Map<String, dynamic> toJson() {
    return {'key': key, 'label': label};
  }

  factory GenreModel.fromEntity(Genre genre) {
    return GenreModel(key: genre.key, label: genre.label);
  }
  Genre toEntity() {
    return Genre(key: key, label: label);
  }
}
