import 'dart:typed_data';
import 'dart:io' show File;
import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as path;
import 'package:charsoo_movie_admin/features/movie/data/dto/create_movie_dto.dart';
import '../../../../../core/network/api_client.dart';

class CancelableChunkedUploader {
  final ApiClient apiClient;
  final int chunkSize;

  CancelableChunkedUploader({
    required this.apiClient,
    this.chunkSize = 5 * 1024 * 1024, // 5MB
  });

  bool _paused = false;
  bool _canceled = false;

  void pause() => _paused = true;
  void resume() => _paused = false;
  void cancel() => _canceled = true;

  Future<Map<String, dynamic>> uploadFile({
    String? filePath, // موبایل/دسکتاپ
    Uint8List? fileBytes, // وب
    required CreateMovieDto movieData,
    void Function(double progress)? onProgress,
    String? fileName, // فقط وب
  }) async {
    late final int fileSize;

    if (kIsWeb) {
      fileName ??= 'video.mp4';
      fileSize = fileBytes!.length;
    } else {
      fileName = path.basename(filePath!);
      final file = File(filePath);
      fileSize = await file.length();
    }

    // مرحله ۱: initiate upload
    final init = await apiClient.post(
      '/movies/media/upload/initiate',
      data: {'fileName': fileName, 'contentType': 'video/mp4'},
    );
    print('INIT response: ${init.data}');
    final uploadId = init.data['uploadId'];
    final key = init.data['key'];
    final parts = <Map<String, dynamic>>[];

    int offset = 0;
    int partNumber = 1;

    Stream<List<int>> byteStream;

    if (kIsWeb) {
      byteStream = Stream.fromIterable(
        List.generate((fileSize / chunkSize).ceil(), (i) {
          final start = i * chunkSize;
          final end = (start + chunkSize > fileSize)
              ? fileSize
              : start + chunkSize;
          return fileBytes!.sublist(start, end);
        }),
      );
    } else {
      final file = File(filePath!);
      byteStream = file.openRead();
    }

    // آپلود هر chunk

    await for (final chunk in byteStream) {
      if (_canceled) {
        await apiClient.post(
          '/movies/media/upload/abort',
          data: {'uploadId': uploadId, 'key': key},
        );
        return {'status': 'canceled'};
      }

      if (_paused) {
        await Future.doWhile(() async {
          await Future.delayed(const Duration(milliseconds: 100));
          return _paused && !_canceled;
        });
      }
      print(
        'UPLOAD CHUNK request => uploadId:$uploadId key:$key part:$partNumber',
      );
      final formData = FormData.fromMap({
        'chunk': MultipartFile.fromBytes(
          chunk,
          filename: 'chunk_$partNumber.mp4',
        ),
        'uploadId': uploadId,
        'partNumber': partNumber,
        'key': key,
      });

      final chunkResult = await apiClient.uploadChunk(
        path: '/movies/media/upload/chunk',
        formData: formData,
      );

      parts.add({'ETag': chunkResult.data['ETag'], 'PartNumber': partNumber});

      offset += chunk.length;
      partNumber++;

      if (onProgress != null) onProgress(offset / fileSize);
    }

    print('COMPLETE request => uploadId:$uploadId key:$key parts:$parts');
    final complete = await apiClient.post(
      '/movies/media/upload/complete',
      data: {
        'uploadId': uploadId,
        'key': key,
        'parts': parts,
        'movieData': movieData.toJson(),
      },
    );
    print('COMPLETE response: ${complete.data}');
    return complete.data;
  }
}
