import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/shift_model.dart';
import '../models/user_model.dart';

final formattedDateProvider = Provider.family<String, DateTime>((ref, date) {
  return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
});

final repositoryProvider = NotifierProvider<MockRepository, List<Shift>>(
  MockRepository.new,
);

class MockRepository extends Notifier<List<Shift>> {
  // Mock Users
  final List<User> _users = const [
    User(id: '1', name: 'Alice', role: UserRole.staff),
    User(id: '2', name: 'Bob', role: UserRole.staff),
    User(id: '3', name: 'Charlie', role: UserRole.staff),
    User(id: '4', name: 'David', role: UserRole.staff),
    User(id: '5', name: 'Eve', role: UserRole.staff),
    User(id: '99', name: 'テスト太郎', role: UserRole.staff), // Test User
  ];

  @override
  List<Shift> build() {
    return _generateMockShifts();
  }

  // Mock Shifts
  List<Shift> _generateMockShifts() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // Explicit year/month for the requested Dec 20/21 dates?
    // The user asked for "12月20日" (Dec 20) and "12月21日".
    // Assuming current year. If today is far from Dec, it might not show in calendar defaults (often shows current month).
    // However, to make it visible "regardless", we should probably put it in the CURRENT month if appropriate,
    // OR just use explicit dates and ensure calendar can navigate there.
    // Let's use the current year's December for exactness, or relative if "12/20" meant "Dec 20th of this year".
    // Actually, user said "12月20日". Let's assume 2024 or 2025 (current year).

    // NOTE: To ensure they appear in a "staff screen", if the current user logs in as "Test Taro" (id 99),
    // they need to see these.

    return [
      Shift(
        id: 's1',
        userId: '1',
        userName: 'Alice',
        startTime: today.add(const Duration(hours: 9)),
        endTime: today.add(const Duration(hours: 17)),
        status: ShiftStatus.approved,
      ),
      Shift(
        id: 's2',
        userId: '2',
        userName: 'Bob',
        startTime: today.add(const Duration(hours: 17)),
        endTime: today.add(const Duration(hours: 22)),
        status: ShiftStatus.approved,
      ),
      Shift(
        id: 's3',
        userId: '1',
        userName: 'Alice',
        startTime: today.add(const Duration(days: 1, hours: 10)),
        endTime: today.add(const Duration(days: 1, hours: 15)),
        status: ShiftStatus.approved,
      ),
      // Test Taro Shifts
      Shift(
        id: 't1',
        userId: '99',
        userName: 'テスト太郎',
        startTime: DateTime(now.year, 12, 20, 10, 0),
        endTime: DateTime(now.year, 12, 20, 15, 0),
        status: ShiftStatus.pending, // Unapproved
      ),
      Shift(
        id: 't2',
        userId: '99',
        userName: 'テスト太郎',
        startTime: DateTime(now.year, 12, 21, 17, 0),
        endTime: DateTime(now.year, 12, 21, 22, 0),
        status: ShiftStatus.approved, // Approved
      ),
    ];
  }

  void addShift(Shift shift) {
    state = [...state, shift];
  }

  void updateShift(Shift shift) {
    state = [
      for (final s in state)
        if (s.id == shift.id) shift else s,
    ];
  }

  void deleteShift(String id) {
    state = state.where((s) => s.id != id).toList();
  }

  // Helper methods that work on the current state
  // Note: These should be called when you have the state, or used by the UI filtering manual state.
  // But for convenience, we can exposing methods that filter 'state'.
  // Calling these from UI (e.g. repo.getShiftsForDate) will use the LATEST state at that moment,
  // but won't trigger rebuilds if used inside build without watching state.

  List<Shift> getShiftsForDate(DateTime date) {
    // We use 'state' which is the current list
    return state.where((s) {
      return s.startTime.year == date.year &&
          s.startTime.month == date.month &&
          s.startTime.day == date.day;
    }).toList();
  }

  List<User> getUnsubmittedStaff() {
    final userIdsWithShifts = state.map((s) => s.userId).toSet();
    return _users.where((u) => !userIdsWithShifts.contains(u.id)).toList();
  }

  List<User> getAllStaff() {
    return _users;
  }
}
