part of 'add_user_bloc.dart';

abstract class AddUserEvent extends Equatable {
  const AddUserEvent();

  @override
  List<Object?> get props => [];
}

class SubmitAddUser extends AddUserEvent {
  final String name;
  final String phone;
  final int age;
  final String? imageUrl;

  const SubmitAddUser({
    required this.name,
    required this.phone,
    required this.age,
    this.imageUrl,
  });

  @override
  List<Object?> get props => [name, phone, age, imageUrl];
}
