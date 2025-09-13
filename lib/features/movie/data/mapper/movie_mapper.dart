import '../model/actor_model.dart';
import '../dto/create_movie_dto.dart';
import '../../domain/entity/movie.dart';
import '../../domain/entity/actor_entity.dart';

class MovieMapper {
  // تبدیل MovieEntity به CreateMovieDto
  static CreateMovieDto movieEntityToDto(MovieEntity movie) {
    return CreateMovieDto(
      title: movie.title!,
      description: movie.description,
      director: movie.director,
      releaseYear: movie.releaseYear!,
      genres: movie.genres!,
      actors: movie.actors?.map(actorEntityToModel).toList(),
      thumbnailUrl: movie.thumbnailUrl,
      videoUrl: movie.videoUrl,
      cast: movie.cast,
      countries: movie.countries,
      durationMinutes: movie.durationMinutes,
      tags: movie.tags,
      isPremium: movie.isPremium,
    );
  }

  // تبدیل ActorEntity به ActorModel
  static ActorModel actorEntityToModel(ActorEntity actor) {
    return ActorModel(id: actor.id, name: actor.name, photoUrl: actor.photoUrl);
  }

  // در صورت نیاز، برعکس هم می‌تونید اضافه کنید
}
