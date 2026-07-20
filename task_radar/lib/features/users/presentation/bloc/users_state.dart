import 'package:equatable/equatable.dart';
import 'package:task_radar/features/users/domain/entities/user_list_entity.dart';

sealed class UsersState extends Equatable {
  const UsersState();

  @override
  List<Object?> get props => [];
}

class UsersInitial extends UsersState {
  const UsersInitial();
}

class UsersLoading extends UsersState {
  const UsersLoading();
}

class UsersLoaded extends UsersState {
  final List<UserListEntity> users;
  final int total;
  final bool hasReachedMax;
  final bool isLoadingMore;
  final String? roleFilter;
  final String searchQuery;

  const UsersLoaded({
    required this.users,
    required this.total,
    this.hasReachedMax = false,
    this.isLoadingMore = false,
    this.roleFilter,
    this.searchQuery = '',
  });

  UsersLoaded copyWith({
    List<UserListEntity>? users,
    int? total,
    bool? hasReachedMax,
    bool? isLoadingMore,
    String? Function()? roleFilter,
    String? searchQuery,
  }) => UsersLoaded(
    users: users ?? this.users,
    total: total ?? this.total,
    hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    roleFilter: roleFilter != null ? roleFilter() : this.roleFilter,
    searchQuery: searchQuery ?? this.searchQuery,
  );

  List<UserListEntity> get filteredUsers {
    var result = users;
    if (roleFilter != null) {
      result = result.where((u) => u.role == roleFilter).toList();
    }
    if (searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      result = result.where((u) {
        final fullName = '${u.firstName} ${u.lastName}'.toLowerCase();
        return fullName.contains(q) || u.email.toLowerCase().contains(q);
      }).toList();
    }
    return result;
  }

  @override
  List<Object?> get props => [
    users,
    total,
    hasReachedMax,
    isLoadingMore,
    roleFilter,
    searchQuery,
  ];
}

class UsersFailure extends UsersState {
  final String message;

  const UsersFailure(this.message);

  @override
  List<Object?> get props => [message];
}
