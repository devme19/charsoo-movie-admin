class ServerException implements Exception {
  final String message;
  ServerException(this.message);
  @override
  String toString() => message;
}

class CacheException implements Exception {
  @override
  String toString() => 'خطای کش';
}
