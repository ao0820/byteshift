import '../models/user_model.dart';

class MockUsers {
  static const List<User> staffUsers = [
    User(
      id: 'user_a',
      name: '鈴木一郎',
      role: UserRole.staff,
      emergencyContact: '090-1111-2222',
    ),
    User(
      id: 'user_b',
      name: '佐藤花子',
      role: UserRole.staff,
      emergencyContact: '090-3333-4444',
    ),
  ];

  static const Map<String, String> staffPasswords = {
    'user_a': '201',
    'user_b': '202',
  };

  static User? authenticateStaff(String id, String password) {
    if (staffPasswords[id] == password) {
      return staffUsers.firstWhere(
        (user) => user.id == id,
        orElse: () => throw Exception('User not found'),
      );
    }
    return null;
  }
}
