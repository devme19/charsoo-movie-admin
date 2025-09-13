import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failure_message_mapper.dart';
import '../../features/auth/data/datasources/local_data_source/auth_local_data_source.dart';

class ApiClient {
  final Dio _dio;
  final AuthLocalDataSource authLocalDataSource;

  ApiClient({required String baseUrl, required this.authLocalDataSource})
    : _dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 15),
          headers: {'Content-Type': 'application/json'},
        ),
      ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await authLocalDataSource.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }
  Future<Response> post(String path, {Map<String, dynamic>? data}) async {
    try {
      return await _dio.post(path, data: data);
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final message = e.response?.data['message'];
      final failure = FailureMessageMapper.fromStatusCode(
        statusCode ?? 0,
        message,
      );
      throw ServerException(failure.message);
    } catch (e) {
      throw ServerException('خطای ناشناخته در هنگام ارسال درخواست');
    }
  }

  Future<Response> get(String path, {Map<String, dynamic>? queryParams}) async {
    try {
      return await _dio.get(path, queryParameters: queryParams);
    } on DioException catch (e, stackTrace) {
      final statusCode = e.response?.statusCode ?? 0;
      final message = e.response?.data != null
          ? e.response!.data.toString()
          : e.message;
      final failure = FailureMessageMapper.fromStatusCode(statusCode, message);
      print('status code: $statusCode');
      print('message: $message');
      print('failure: $failure');
      throw ServerException('${failure.message} (status code: $statusCode)');
    } catch (e) {
      throw ServerException('خطای ناشناخته در هنگام دریافت اطلاعات: $e');
    }
  }

  Future<Response> patch(String path, {Map<String, dynamic>? data}) async {
    try {
      return await _dio.patch(path, data: data);
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final message = e.response?.data['message'];
      final failure = FailureMessageMapper.fromStatusCode(
        statusCode ?? 0,
        message,
      );
      print('status code: $statusCode');
      print('message: $message');
      print('failure: $failure');
      throw ServerException(failure.message);
    } catch (e) {
      throw ServerException('خطای ناشناخته در هنگام ارسال درخواست PUT: $e');
    }
  }

  Future<Response> delete(String path) async {
    try {
      return await _dio.delete(path);
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final message = e.response?.data['message'];
      final failure = FailureMessageMapper.fromStatusCode(
        statusCode ?? 0,
        message,
      );
      throw ServerException(failure.message);
    } catch (e) {
      throw ServerException('خطای ناشناخته در هنگام حذف درخواست: $e');
    }
  }

  Future<Response> uploadChunk({
    required String path,
    required FormData formData,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.post(
        path,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode ?? 0;
      final message = e.response?.data?['message'] ?? e.message;
      final failure = FailureMessageMapper.fromStatusCode(statusCode, message);
      throw ServerException(failure.message);
    } catch (e) {
      throw ServerException('خطای ناشناخته هنگام آپلود chunk: $e');
    }
  }
}
