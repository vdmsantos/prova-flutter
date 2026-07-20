import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_radar/features/users/domain/usecases/get_users_usecase.dart';
import 'package:task_radar/features/users/presentation/bloc/users_event.dart';
import 'package:task_radar/features/users/presentation/bloc/users_state.dart';

class UsersBloc extends Bloc<UsersEvent, UsersState> {
  final GetUsersUseCase _getUsersUseCase;
  static const _pageSize = 10;

  UsersBloc({required GetUsersUseCase getUsersUseCase})
    : _getUsersUseCase = getUsersUseCase,
      super(const UsersInitial()) {
    on<UsersFetched>(_onFetched);
    on<UsersNextPageFetched>(_onNextPage);
    on<UsersFilterChanged>(_onFilterChanged);
    on<UsersSearchChanged>(_onSearchChanged);
  }

  Future<void> _onFetched(UsersFetched event, Emitter<UsersState> emit) async {
    emit(const UsersLoading());
    final result = await _getUsersUseCase(
      const GetUsersParams(limit: _pageSize, skip: 0),
    );
    result.fold(
      (failure) => emit(UsersFailure(failure.message)),
      (response) => emit(
        UsersLoaded(
          users: response.users,
          total: response.total,
          hasReachedMax: response.users.length >= response.total,
        ),
      ),
    );
  }

  Future<void> _onNextPage(
    UsersNextPageFetched event,
    Emitter<UsersState> emit,
  ) async {
    final currentState = state;
    if (currentState is! UsersLoaded ||
        currentState.hasReachedMax ||
        currentState.isLoadingMore)
      return;

    emit(currentState.copyWith(isLoadingMore: true));

    final result = await _getUsersUseCase(
      GetUsersParams(limit: _pageSize, skip: currentState.users.length),
    );
    result.fold((failure) => emit(UsersFailure(failure.message)), (response) {
      final allUsers = [...currentState.users, ...response.users];
      emit(
        currentState.copyWith(
          users: allUsers,
          total: response.total,
          hasReachedMax: allUsers.length >= response.total,
          isLoadingMore: false,
        ),
      );
    });
  }

  void _onFilterChanged(UsersFilterChanged event, Emitter<UsersState> emit) {
    final currentState = state;
    if (currentState is! UsersLoaded) return;
    emit(currentState.copyWith(roleFilter: () => event.roleFilter));
  }

  void _onSearchChanged(UsersSearchChanged event, Emitter<UsersState> emit) {
    final currentState = state;
    if (currentState is! UsersLoaded) return;
    emit(currentState.copyWith(searchQuery: event.query));
  }
}
