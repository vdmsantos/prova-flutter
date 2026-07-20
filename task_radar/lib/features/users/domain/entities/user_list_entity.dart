import 'package:equatable/equatable.dart';

class UserListEntity extends Equatable {
  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String image;
  final String role;

  const UserListEntity({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.image,
    required this.role,
  });

  @override
  List<Object?> get props => [id, firstName, lastName, email, image, role];
}
