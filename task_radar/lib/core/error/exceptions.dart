import 'package:task_radar/core/constants/app_strings.dart';

class ServerException implements Exception {
  final String message;
  final int? statusCode;

  const ServerException({required this.message, this.statusCode});
}

class CacheException implements Exception {
  final String message;

  const CacheException({required this.message});
}

class UnauthorizedException implements Exception {
  final String message;

  const UnauthorizedException({this.message = AppStrings.sessionExpired});
}

class NetworkException implements Exception {
  const NetworkException();
}

class RemoteConfigException implements Exception {
  final String message;

  const RemoteConfigException({required this.message});
}
