import 'dart:math' as math;
import 'dart:ui';

import 'package:test124/features/users/data/users_api.dart';
import 'package:test124/features/users/models/user_record.dart';
import 'package:test124/features/users/users_config.dart';

class MockUsersApi implements UsersApi {
  MockUsersApi();

  final math.Random _random = math.Random();

  static const List<String> _dummyNames = <String>[
    'Alex',
    'Maria',
    'Nikos',
    'Eleni',
    'Dimitris',
    'Sofia',
    'Giorgos',
    'Anna',
    'Kostas',
    'Ioanna',
    'Petros',
    'Katerina',
    'Manos',
    'Christina',
    'Vasilis',
    'Zoe',
    'Panos',
    'Iris',
    'Stella',
    'Andreas',
  ];

  static const List<Color> _dummyColors = <Color>[
    Color(0xFFE53935),
    Color(0xFFD81B60),
    Color(0xFF8E24AA),
    Color(0xFF5E35B1),
    Color(0xFF3949AB),
    Color(0xFF1E88E5),
    Color(0xFF039BE5),
    Color(0xFF00ACC1),
    Color(0xFF00897B),
    Color(0xFF43A047),
    Color(0xFF7CB342),
    Color(0xFFC0CA33),
    Color(0xFFFDD835),
    Color(0xFFFFB300),
    Color(0xFFFB8C00),
    Color(0xFFF4511E),
    Color(0xFF6D4C41),
    Color(0xFF757575),
    Color(0xFF546E7A),
    Color(0xFF2E7D32),
  ];

  static final List<UserRecord> _allUsers = List.generate(kTotalUsers, (index) {
    final id = index + 1;
    return UserRecord(
      id: id,
      username: 'user$id',
      firstName: 'First$id',
      lastName: 'Last$id',
      email: 'user$id@example.com',
      age: 18 + (id % 43),
      extraName: 'Alex',
      color: _dummyColors.first,
    );
  });

  @override
  int get totalPages => (kTotalUsers / kPageSize).ceil();

  @override
  Future<List<UserRecord>> fetchPage(int page) async {
    if (page < 1 || page > totalPages) {
      return const [];
    }

    await Future<void>.delayed(const Duration(seconds: 1));

    final start = (page - 1) * kPageSize;
    final end = math.min(start + kPageSize, _allUsers.length);
    final slice = _allUsers.sublist(start, end);

    return slice
        .map(
          (user) => UserRecord(
            id: user.id,
            username: user.username,
            firstName: user.firstName,
            lastName: user.lastName,
            email: user.email,
            age: user.age,
            extraName: _dummyNames[_random.nextInt(_dummyNames.length)],
            color: _dummyColors[_random.nextInt(_dummyColors.length)],
          ),
        )
        .toList();
  }
}
