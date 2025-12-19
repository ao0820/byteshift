enum UserRole { leader, staff, manager }

class User {
  final String id;
  final String name;
  final UserRole role;
  final String emergencyContact;

  const User({
    required this.id,
    required this.name,
    required this.role,
    this.emergencyContact = '090-0000-0000', // Default for easy migration
  });
}

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.leader:
        return 'バイトリーダー';
      case UserRole.staff:
        return 'スタッフ';
      case UserRole.manager:
        return '店長';
    }
  }
}
