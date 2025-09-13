import 'dart:typed_data';

import 'package:charsoo_movie_admin/features/movie/data/dto/create_movie_dto.dart';

import '../../features/movie/data/datasources/cancelable_chunked_uploader.dart';

class UploadManager {
  final Map<String, CancelableChunkedUploader> _uploaders = {};

  Future<Map<String, dynamic>> addUpload({
    required String id,
    required CancelableChunkedUploader uploader,
    String? filePath, // موبایل/دسکتاپ
    Uint8List? fileBytes, // وب
    required CreateMovieDto movieData,
    void Function(double progress)? onProgress,
  }) async {
    if (_uploaders.containsKey(id)) {
      throw Exception('یک آپلود با این ID قبلاً وجود دارد');
    }

    _uploaders[id] = uploader;

    try {
      final result = await uploader.uploadFile(
        filePath: filePath,
        fileBytes: fileBytes, // اضافه شد
        movieData: movieData,
        onProgress: onProgress,
      );
      return result;
    } catch (e) {
      throw Exception('خطا در آپلود فایل: $e');
    } finally {
      // حتی اگر خطا رخ داد یا آپلود کامل شد، uploader را از لیست پاک می‌کنیم
      _uploaders.remove(id);
    }
  }

  void pause(String id) => _uploaders[id]?.pause();
  void resume(String id) => _uploaders[id]?.resume();
  void cancel(String id) {
    _uploaders[id]?.cancel();
    _uploaders.remove(id);
  }

  bool isUploading(String id) => _uploaders.containsKey(id);

  void cancelAll() {
    _uploaders.forEach((_, uploader) => uploader.cancel());
    _uploaders.clear();
  }
}
