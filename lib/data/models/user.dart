import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String name;
  final String phone;
  final int age;
  final String? imageUrl;

  const User({
    required this.id,
    required this.name,
    required this.phone,
    required this.age,
    this.imageUrl,
  });

  bool get isAbove60 => age > 60;

  User copyWith({
    String? id,
    String? name,
    String? phone,
    int? age,
    String? imageUrl,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      age: age ?? this.age,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  @override
  List<Object?> get props => [id, name, phone, age, imageUrl];
}
