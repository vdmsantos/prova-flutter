import 'package:equatable/equatable.dart';

sealed class UsersEvent extends Equatable {
  const UsersEvent();

  @override
  List<Object?> get props => [];
}

class UsersFetched extends UsersEvent {
  const UsersFetched();
}

class UsersNextPageFetched extends UsersEvent {
  const UsersNextPageFetched();
}

class UsersFilterChanged extends UsersEvent {
  final String? roleFilter;

  const UsersFilterChanged(this.roleFilter);

  @override
  List<Object?> get props => [roleFilter];
}

class UsersSearchChanged extends UsersEvent {
  final String query;

  const UsersSearchChanged(this.query);

  @override
  List<Object?> get props => [query];
}
