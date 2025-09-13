import '../../domain/entity/actor_entity.dart';

class ActorModel extends ActorEntity {
  ActorModel({
    super.id,
    super.name,
    super.photoUrl,
    super.createdAt,
    super.updatedAt,
  });

  factory ActorModel.fromJson(Map<String, dynamic> json) {
    return ActorModel(
      id: json['id'],
      name: json['name'],
      photoUrl: json['photoUrl'] ?? '',
      // createdAt: DateTime.parse(json['createdAt']),
      // updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'photoUrl': photoUrl};
  }

  factory ActorModel.fromEntity(ActorEntity entity) {
    return ActorModel(
      id: entity.id,
      name: entity.name,
      photoUrl: entity.photoUrl,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  ActorEntity toEntity() {
    return ActorEntity(
      id: id,
      name: name,
      photoUrl: photoUrl,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
