import '../models/shift_model.dart';

class ShiftRepository {
  static final ShiftRepository _instance = ShiftRepository._internal();
  factory ShiftRepository() => _instance;
  ShiftRepository._internal();

  final List<Shift> _shifts = [];

  // Add a shift
  void addShift(Shift shift) {
    _shifts.add(shift);
  }

  // Get shifts by User ID
  List<Shift> getShiftsByUserId(String userId) {
    return _shifts.where((s) => s.userId == userId).toList();
  }

  // Get all pending shifts (for Leader)
  List<Shift> getPendingShifts() {
    return _shifts.where((s) => s.status == ShiftStatus.pending).toList();
  }

  // Get pending shifts for specific user
  List<Shift> getPendingShiftsByUserId(String userId) {
    return _shifts
        .where((s) => s.userId == userId && s.status == ShiftStatus.pending)
        .toList();
  }

  // Get actionable shifts (pending or changeRequested)
  List<Shift> getActionableShiftsByUserId(String userId) {
    return _shifts
        .where(
          (s) =>
              s.userId == userId &&
              (s.status == ShiftStatus.pending ||
                  s.status == ShiftStatus.changeRequested),
        )
        .toList();
  }

  // Get all shifts (for Manager)
  List<Shift> getAllShifts() {
    return List.unmodifiable(_shifts);
  }

  // Update status
  void updateStatus(String shiftId, ShiftStatus newStatus) {
    final index = _shifts.indexWhere((s) => s.id == shiftId);
    if (index != -1) {
      final oldShift = _shifts[index];
      _shifts[index] = Shift(
        id: oldShift.id,
        userId: oldShift.userId,
        userName: oldShift.userName,
        startTime: oldShift.startTime,
        endTime: oldShift.endTime,
        status: newStatus,
      );
    }
  }
}
