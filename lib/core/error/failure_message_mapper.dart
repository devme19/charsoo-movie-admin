import 'failures.dart';

class FailureMessageMapper {
  static Failure fromStatusCode(int statusCode, String? rawMessage) {
    switch (statusCode) {
      case 404:
        if (rawMessage?.contains('phone number') == true) {
          return ServerFailure('کاربری با این شماره موبایل یافت نشد');
        }
        return ServerFailure('منبع مورد نظر پیدا نشد');

      case 401:
        if (rawMessage?.contains('Incorrect password') == true) {
          return ServerFailure('رمز عبور اشتباه است');
        }
        return ServerFailure('شما مجاز به انجام این عملیات نیستید');

      case 500:
        return ServerFailure('خطای داخلی سرور');

      default:
        return ServerFailure('خطای ناشناخته. لطفاً دوباره تلاش کنید.');
    }
  }
}
