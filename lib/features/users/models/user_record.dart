import 'dart:ui';

class UserRecord {
  const UserRecord({
    required this.id,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.age,
    required this.extraName,
    required this.color,
  });

  final int id;
  final String username;
  final String firstName;
  final String lastName;
  final String email;
  final int age;
  final String extraName;
  final Color color;
}
