import 'package:dio/dio.dart';
import 'package:task_radar/core/constants/api_constants.dart';
import 'package:task_radar/core/error/exceptions.dart';
import 'package:task_radar/core/typedefs/typedefs.dart';
import 'package:task_radar/features/auth/data/models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login({required String username, required String password});
  Future<DataMap> getCurrentUser();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio _dio;

  const AuthRemoteDataSourceImpl(this._dio);

  @override
  Future<UserModel> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.login,
        data: {'username': username, 'password': password, 'expiresInMins': 30},
      );
      return UserModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(
        message:
            e.response?.data?['message']?.toString() ??
            e.message ??
            'Erro desconhecido',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<DataMap> getCurrentUser() async {
    try {
      final response = await _dio.get(ApiConstants.currentUser);
      return response.data as DataMap;
    } on DioException catch (e) {
      throw ServerException(
        message:
            e.response?.data?['message']?.toString() ??
            e.message ??
            'Erro desconhecido',
        statusCode: e.response?.statusCode,
      );
    }
  }
}
