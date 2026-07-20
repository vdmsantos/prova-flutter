import 'package:equatable/equatable.dart';
import 'package:task_radar/core/constants/app_strings.dart';

sealed class Failure extends Equatable {
  final String message;

  const Failure({required this.message});

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  final int? statusCode;

  const ServerFailure({required super.message, this.statusCode});

  @override
  List<Object?> get props => [message, statusCode];
}

class CacheFailure extends Failure {
  const CacheFailure({required super.message});
}

class NetworkFailure extends Failure {
  const NetworkFailure({super.message = AppStrings.semConexao});
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({super.message = AppStrings.sessaoExpirada});
}

class RemoteConfigFailure extends Failure {
  const RemoteConfigFailure({required super.message});
}
