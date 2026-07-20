import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:task_radar/core/constants/storage_constants.dart';
import 'package:task_radar/core/network/dio_client.dart';
import 'package:task_radar/core/network/network_info.dart';
import 'package:task_radar/core/router/app_router.dart';
import 'package:task_radar/core/storage/secure_storage.dart';
import 'package:task_radar/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:task_radar/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:task_radar/features/auth/domain/repositories/auth_repository.dart';
import 'package:task_radar/features/auth/domain/usecases/login_usecase.dart';
import 'package:task_radar/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:task_radar/features/feature_flags/data/datasources/remote_config_data_source.dart';
import 'package:task_radar/features/feature_flags/data/repositories/feature_flag_repository_impl.dart';
import 'package:task_radar/features/feature_flags/domain/repositories/feature_flag_repository.dart';
import 'package:task_radar/features/feature_flags/domain/usecases/get_feature_flags_usecase.dart';
import 'package:task_radar/features/feature_flags/presentation/cubit/feature_flag_cubit.dart';
import 'package:task_radar/features/settings/presentation/bloc/theme_bloc.dart';
import 'package:task_radar/features/todos/data/datasources/todo_local_data_source.dart';
import 'package:task_radar/features/todos/data/datasources/todo_remote_data_source.dart';
import 'package:task_radar/features/todos/data/repositories/todo_repository_impl.dart';
import 'package:task_radar/features/todos/domain/repositories/todo_repository.dart';
import 'package:task_radar/features/todos/domain/usecases/create_todo_usecase.dart';
import 'package:task_radar/features/todos/domain/usecases/delete_todo_usecase.dart';
import 'package:task_radar/features/todos/domain/usecases/get_todos_usecase.dart';
import 'package:task_radar/features/todos/domain/usecases/update_todo_usecase.dart';
import 'package:task_radar/features/todos/presentation/bloc/todo_bloc.dart';
import 'package:task_radar/features/users/data/datasources/users_remote_data_source.dart';
import 'package:task_radar/features/users/data/repositories/users_repository_impl.dart';
import 'package:task_radar/features/users/domain/repositories/users_repository.dart';
import 'package:task_radar/features/users/domain/usecases/get_users_usecase.dart';
import 'package:task_radar/features/users/presentation/bloc/users_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  await _initCore();
  _initFeatureFlags();
  _initAuth();
  await _initTodos();
  _initUsers();
  _initSettings();
}

Future<void> _initCore() async {
  sl.registerLazySingleton<SecureStorage>(() => SecureStorageImpl());
  sl.registerLazySingleton<Connectivity>(() => Connectivity());
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));
  sl.registerLazySingleton<Dio>(() => DioClient.create(sl()));
  sl.registerLazySingleton<AppRouter>(() => AppRouter(secureStorage: sl()));

  final settingsBox = await Hive.openBox(StorageConstants.settingsBox);
  sl.registerLazySingleton<Box>(() => settingsBox);
}

void _initSettings() {
  sl.registerFactory<ThemeBloc>(() => ThemeBloc(settingsBox: sl()));
}

void _initFeatureFlags() {
  sl.registerLazySingleton<RemoteConfigDataSource>(
    () => RemoteConfigDataSourceImpl(),
  );
  sl.registerLazySingleton<FeatureFlagRepository>(
    () => FeatureFlagRepositoryImpl(remoteConfigDataSource: sl()),
  );
  sl.registerLazySingleton<GetFeatureFlagsUseCase>(
    () => GetFeatureFlagsUseCase(sl()),
  );
  sl.registerLazySingleton<FeatureFlagCubit>(
    () => FeatureFlagCubit(getFeatureFlagsUseCase: sl()),
  );
}

void _initAuth() {
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
      secureStorage: sl(),
    ),
  );
  sl.registerLazySingleton<LoginUseCase>(() => LoginUseCase(sl()));
  sl.registerFactory<AuthBloc>(() => AuthBloc(loginUseCase: sl()));
}

Future<void> _initTodos() async {
  final todosBox = await Hive.openBox(StorageConstants.todosBox);

  sl.registerLazySingleton<TodoRemoteDataSource>(
    () => TodoRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<TodoLocalDataSource>(
    () => TodoLocalDataSourceImpl(todosBox),
  );
  sl.registerLazySingleton<TodoRepository>(
    () => TodoRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );
  sl.registerLazySingleton<GetTodosUseCase>(() => GetTodosUseCase(sl()));
  sl.registerLazySingleton<CreateTodoUseCase>(() => CreateTodoUseCase(sl()));
  sl.registerLazySingleton<UpdateTodoUseCase>(() => UpdateTodoUseCase(sl()));
  sl.registerLazySingleton<DeleteTodoUseCase>(() => DeleteTodoUseCase(sl()));
  sl.registerLazySingleton<TodoBloc>(
    () => TodoBloc(
      getTodosUseCase: sl(),
      createTodoUseCase: sl(),
      updateTodoUseCase: sl(),
      deleteTodoUseCase: sl(),
    ),
  );
}

void _initUsers() {
  sl.registerLazySingleton<UsersRemoteDataSource>(
    () => UsersRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<UsersRepository>(
    () => UsersRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );
  sl.registerLazySingleton<GetUsersUseCase>(() => GetUsersUseCase(sl()));
  sl.registerFactory<UsersBloc>(() => UsersBloc(getUsersUseCase: sl()));
}
