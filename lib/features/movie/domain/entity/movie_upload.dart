import 'movie.dart';
import 'dart:typed_data';

class MovieUpload {
  final String id;
  final String? filePath; // موبایل/دسکتاپ
  final Uint8List? fileBytes; // وب
  final MovieEntity movie;

  final double progress;
  final bool isPaused;
  final bool isCanceled;
  final bool isCompleted;
  final String? errorMessage;

  MovieUpload({
    required this.id,
    this.filePath,
    this.fileBytes,
    required this.movie,
    this.progress = 0.0,
    this.isPaused = false,
    this.isCanceled = false,
    this.isCompleted = false,
    this.errorMessage,
  });

  MovieUpload copyWith({
    double? progress,
    bool? isPaused,
    bool? isCanceled,
    bool? isCompleted,
    String? errorMessage,
  }) {
    return MovieUpload(
      id: id,
      filePath: filePath,
      fileBytes: fileBytes,
      movie: movie,
      progress: progress ?? this.progress,
      isPaused: isPaused ?? this.isPaused,
      isCanceled: isCanceled ?? this.isCanceled,
      isCompleted: isCompleted ?? this.isCompleted,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
