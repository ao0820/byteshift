enum ShiftStatus { pending, approved, rejected, changeRequested }

class Shift {
  final String id;
  final String userId;
  final String userName;
  final DateTime startTime;
  final DateTime endTime;
  final ShiftStatus status;

  const Shift({
    required this.id,
    required this.userId,
    required this.userName,
    required this.startTime,
    required this.endTime,
    this.status = ShiftStatus.pending,
  });

  // Helper for backward compatibility if needed, or just for counting
  bool get isConfirmed => status == ShiftStatus.approved;
}
