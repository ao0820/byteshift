import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/user_model.dart';

final authProvider = NotifierProvider<AuthNotifier, User?>(AuthNotifier.new);

class AuthNotifier extends Notifier<User?> {
  @override
  User? build() {
    return null;
  }

  void login(UserRole role) {
    // Mock login based on role
    String name;
    switch (role) {
      case UserRole.leader:
        name = 'Byte Leader';
        break;
      case UserRole.staff:
        name = 'Staff Member'; // In real app, would be specific staff
        break;
      case UserRole.manager:
        name = 'Store Manager';
        break;
    }

    state = User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      role: role,
    );
  }

  void logout() {
    state = null;
  }
}
