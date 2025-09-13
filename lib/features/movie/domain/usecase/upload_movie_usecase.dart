import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import '../entity/movie.dart';
import '../repository/movie_repository.dart';
import '../../../../core/error/failures.dart';

class UploadMovieUseCase {
  final MovieRepository repository;

  UploadMovieUseCase(this.repository);

  Future<Either<Failure, void>> call({
    required String uploadId,
    String? filePath, // موبایل/دسکتاپ
    Uint8List? fileBytes, // وب
    required MovieEntity movie,
    void Function(double progress)? onProgress,
  }) {
    if (kIsWeb && fileBytes == null) {
      throw Exception('fileBytes is required on Web');
    }
    if (!kIsWeb && filePath == null) {
      throw Exception('filePath is required on mobile/desktop');
    }

    return repository.uploadMovie(
      uploadId: uploadId,
      filePath: filePath,
      fileBytes: fileBytes,
      movie: movie,
      onProgress: onProgress,
    );
  }

  void pause(String uploadId) => repository.pauseUpload(uploadId);
  void resume(String uploadId) => repository.resumeUpload(uploadId);
  void cancel(String uploadId) => repository.cancelUpload(uploadId);
}
