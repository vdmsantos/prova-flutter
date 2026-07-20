import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class SecureStorage {
  Future<String?> getAccessToken();
  Future<String?> getRefreshToken();
  Future<void> saveAccessToken(String token);
  Future<void> saveRefreshToken(String token);
  Future<void> saveUserRole(String role);
  Future<String?> getUserRole();
  Future<void> saveUserName(String name);
  Future<String?> getUserName();
  Future<void> saveUserEmail(String email);
  Future<String?> getUserEmail();
  Future<void> saveUserPhone(String phone);
  Future<String?> getUserPhone();
  Future<void> saveUserImage(String image);
  Future<String?> getUserImage();
  Future<void> saveUserCompany(String company);
  Future<String?> getUserCompany();
  Future<void> saveUserDepartment(String department);
  Future<String?> getUserDepartment();
  Future<void> saveUserLastName(String lastName);
  Future<String?> getUserLastName();
  Future<void> clearAll();
}

class SecureStorageImpl implements SecureStorage {
  final FlutterSecureStorage _storage;

  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _userRoleKey = 'user_role';
  static const _userNameKey = 'user_name';
  static const _userLastNameKey = 'user_last_name';
  static const _userEmailKey = 'user_email';
  static const _userPhoneKey = 'user_phone';
  static const _userImageKey = 'user_image';
  static const _userCompanyKey = 'user_company';
  static const _userDepartmentKey = 'user_department';

  const SecureStorageImpl({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  @override
  Future<String?> getAccessToken() => _storage.read(key: _accessTokenKey);

  @override
  Future<String?> getRefreshToken() => _storage.read(key: _refreshTokenKey);

  @override
  Future<void> saveAccessToken(String token) =>
      _storage.write(key: _accessTokenKey, value: token);

  @override
  Future<void> saveRefreshToken(String token) =>
      _storage.write(key: _refreshTokenKey, value: token);

  @override
  Future<void> saveUserRole(String role) =>
      _storage.write(key: _userRoleKey, value: role);

  @override
  Future<String?> getUserRole() => _storage.read(key: _userRoleKey);

  @override
  Future<void> saveUserName(String name) =>
      _storage.write(key: _userNameKey, value: name);

  @override
  Future<String?> getUserName() => _storage.read(key: _userNameKey);

  @override
  Future<void> saveUserLastName(String lastName) =>
      _storage.write(key: _userLastNameKey, value: lastName);

  @override
  Future<String?> getUserLastName() => _storage.read(key: _userLastNameKey);

  @override
  Future<void> saveUserEmail(String email) =>
      _storage.write(key: _userEmailKey, value: email);

  @override
  Future<String?> getUserEmail() => _storage.read(key: _userEmailKey);

  @override
  Future<void> saveUserPhone(String phone) =>
      _storage.write(key: _userPhoneKey, value: phone);

  @override
  Future<String?> getUserPhone() => _storage.read(key: _userPhoneKey);

  @override
  Future<void> saveUserImage(String image) =>
      _storage.write(key: _userImageKey, value: image);

  @override
  Future<String?> getUserImage() => _storage.read(key: _userImageKey);

  @override
  Future<void> saveUserCompany(String company) =>
      _storage.write(key: _userCompanyKey, value: company);

  @override
  Future<String?> getUserCompany() => _storage.read(key: _userCompanyKey);

  @override
  Future<void> saveUserDepartment(String department) =>
      _storage.write(key: _userDepartmentKey, value: department);

  @override
  Future<String?> getUserDepartment() => _storage.read(key: _userDepartmentKey);

  @override
  Future<void> clearAll() => _storage.deleteAll();
}
