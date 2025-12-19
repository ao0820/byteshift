import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/shift_model.dart';
import '../../models/user_model.dart'; // Implies we need mock users access for emergency contact if not in shift model
import '../../repositories/shift_repository.dart';
// Note: Shift model has userName but not emergency contact.
// We should fetch User object from mock users or repo to get emergency contact.
import '../../repositories/mock_users.dart';

class DailyGanttChartScreen extends StatelessWidget {
  final DateTime date;

  const DailyGanttChartScreen({super.key, required this.date});

  List<Shift> _getShiftsForDay() {
    final repo = ShiftRepository();
    // In a real app we would have a better query method.
    // Here we get all and filter.
    final allShifts = repo.getAllShifts();
    return allShifts.where((s) {
      // Filter for same day
      return s.startTime.year == date.year &&
          s.startTime.month == date.month &&
          s.startTime.day == date.day &&
          s.status == ShiftStatus.approved;
    }).toList();
  }

  User? _findUser(String userId) {
    try {
      return MockUsers.staffUsers.firstWhere((u) => u.id == userId);
    } catch (e) {
      return null;
    }
  }

  void _showEmergencyContact(BuildContext context, Shift shift) {
    final user = _findUser(shift.userId);
    final contact = user?.emergencyContact ?? '不明';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('${shift.userName}の緊急連絡先'),
          content: Row(
            children: [
              const Icon(Icons.phone, color: Colors.green),
              const SizedBox(width: 8),
              Text(contact, style: const TextStyle(fontSize: 18)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('閉じる'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final shifts = _getShiftsForDay();

    return Scaffold(
      appBar: AppBar(title: Text('${DateFormat('MM/dd').format(date)} シフト表')),
      body: shifts.isEmpty
          ? const Center(child: Text('この日の確定シフトはありません'))
          : ListView.builder(
              itemCount: shifts.length,
              itemBuilder: (context, index) {
                final shift = shifts[index];
                // Simple Gantt-like row: Name | Bar | Time
                // Calculate width based on time? For simplicity let's just make a visual bar representation
                // Or better, just a nice list tile with visual bar.

                final duration = shift.endTime
                    .difference(shift.startTime)
                    .inHours;

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: InkWell(
                    onTap: () => _showEmergencyContact(context, shift),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                shift.userName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${DateFormat('HH:mm').format(shift.startTime)} - ${DateFormat('HH:mm').format(shift.endTime)}',
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          // Visual Bar
                          Container(
                            height: 20,
                            width:
                                (duration * 20).toDouble() +
                                50, // Arbitrary width scaling
                            decoration: BoxDecoration(
                              color: Colors.blueAccent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
