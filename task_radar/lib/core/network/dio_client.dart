import 'package:dio/dio.dart';
import 'package:task_radar/core/constants/api_constants.dart';
import 'package:task_radar/core/constants/app_constants.dart';
import 'package:task_radar/core/network/auth_interceptor.dart';
import 'package:task_radar/core/network/logging_interceptor.dart';
import 'package:task_radar/core/storage/secure_storage.dart';

class DioClient {
  const DioClient._();

  static Dio create(SecureStorage secureStorage) {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(
          milliseconds: AppConstants.connectTimeout,
        ),
        receiveTimeout: const Duration(
          milliseconds: AppConstants.receiveTimeout,
        ),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        queryParameters: {'delay': AppConstants.apiDelayMs},
      ),
    );

    dio.interceptors.addAll([
      AuthInterceptor(dio: dio, secureStorage: secureStorage),
      LoggingInterceptor(),
    ]);

    return dio;
  }
}
