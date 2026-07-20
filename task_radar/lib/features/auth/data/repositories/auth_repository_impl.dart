import 'package:dartz/dartz.dart';
import 'package:task_radar/core/error/exceptions.dart';
import 'package:task_radar/core/error/failures.dart';
import 'package:task_radar/core/network/network_info.dart';
import 'package:task_radar/core/storage/secure_storage.dart';
import 'package:task_radar/core/typedefs/typedefs.dart';
import 'package:task_radar/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:task_radar/features/auth/domain/entities/user_entity.dart';
import 'package:task_radar/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final NetworkInfo _networkInfo;
  final SecureStorage _secureStorage;

  const AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required NetworkInfo networkInfo,
    required SecureStorage secureStorage,
  }) : _remoteDataSource = remoteDataSource,
       _networkInfo = networkInfo,
       _secureStorage = secureStorage;

  @override
  ResultFuture<UserEntity> login({
    required String username,
    required String password,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final userModel = await _remoteDataSource.login(
        username: username,
        password: password,
      );
      await _secureStorage.saveAccessToken(userModel.accessToken ?? '');
      await _secureStorage.saveRefreshToken(userModel.refreshToken ?? '');
      await _secureStorage.saveUserName(userModel.firstName);
      await _fetchAndCacheUserProfile();
      return Right(userModel);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    }
  }

  Future<void> _fetchAndCacheUserProfile() async {
    try {
      final data = await _remoteDataSource.getCurrentUser();
      final role = data['role'] as String?;
      if (role != null) await _secureStorage.saveUserRole(role);

      final email = data['email'] as String?;
      if (email != null) await _secureStorage.saveUserEmail(email);

      final lastName = data['lastName'] as String?;
      if (lastName != null) await _secureStorage.saveUserLastName(lastName);

      final phone = data['phone'] as String?;
      if (phone != null) await _secureStorage.saveUserPhone(phone);

      final image = data['image'] as String?;
      if (image != null) await _secureStorage.saveUserImage(image);

      final company = data['company'] as Map<String, dynamic>?;
      if (company != null) {
        final companyName = company['name'] as String?;
        if (companyName != null) {
          await _secureStorage.saveUserCompany(companyName);
        }
        final department = company['department'] as String?;
        if (department != null) {
          await _secureStorage.saveUserDepartment(department);
        }
      }
    } catch (_) {}
  }
}
