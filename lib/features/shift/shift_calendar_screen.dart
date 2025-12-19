import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../../repositories/mock_repository.dart';
import '../../models/shift_model.dart';
import '../../models/user_model.dart';
import '../auth/auth_provider.dart';
import 'staff_shift_list_screen.dart';

// --- MAIN WRAPPER COMPONENT --- //
class ShiftCalendarScreen extends ConsumerStatefulWidget {
  const ShiftCalendarScreen({super.key});

  @override
  ConsumerState<ShiftCalendarScreen> createState() =>
      _ShiftCalendarScreenState();
}

class _ShiftCalendarScreenState extends ConsumerState<ShiftCalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  // --- LEADER VIEW (COMPLEX) --- //
  Widget _buildLeaderApprovalSection(List<Shift> shifts, MockRepository repo) {
    final pendingShifts = shifts
        .where((s) => s.status == ShiftStatus.pending)
        .toList();
    if (pendingShifts.isEmpty) return const SizedBox.shrink();

    return Container(
      color: Colors.orange.shade50,
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              "未承認シフト一覧",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.deepOrange,
              ),
            ),
          ),
          ...pendingShifts.map((shift) {
            return Card(
              child: ListTile(
                title: Text(
                  "${shift.userName}: ${DateFormat.Hm().format(shift.startTime)}-${DateFormat.Hm().format(shift.endTime)}",
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.check, color: Colors.green),
                      onPressed: () {
                        repo.updateShift(
                          Shift(
                            id: shift.id,
                            userId: shift.userId,
                            userName: shift.userName,
                            startTime: shift.startTime,
                            endTime: shift.endTime,
                            status: ShiftStatus.approved,
                          ),
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.red),
                      onPressed: () {
                        repo.updateShift(
                          Shift(
                            id: shift.id,
                            userId: shift.userId,
                            userName: shift.userName,
                            startTime: shift.startTime,
                            endTime: shift.endTime,
                            status: ShiftStatus.rejected,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // --- BUILD METHOD --- //
  @override
  Widget build(BuildContext context) {
    // Watch for changes
    ref.watch(repositoryProvider);
    final repo = ref.read(repositoryProvider.notifier);
    final authUser = ref.watch(authProvider);

    if (authUser == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Role-based View Switching -> NEW SEPARATE SCREEN
    if (authUser.role == UserRole.staff) {
      return const StaffShiftListScreen();
    }

    // LEADER / MANAGER VIEW (Original)
    final shifts = repo.getShiftsForDate(_selectedDay ?? _focusedDay);

    return Scaffold(
      appBar: AppBar(
        title: InkWell(
          onTap: () => ref.read(authProvider.notifier).logout(),
          child: const Text(
            'バイトシフト',
            style: TextStyle(
              decoration: TextDecoration.underline,
              decorationColor: Colors.white,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authProvider.notifier).logout(),
          ),
        ],
      ),
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2024, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            locale: 'ja_JP',
            calendarFormat: _calendarFormat,
            selectedDayPredicate: (day) {
              return isSameDay(_selectedDay, day);
            },
            onDaySelected: (selectedDay, focusedDay) {
              if (!isSameDay(_selectedDay, selectedDay)) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              }
            },
            onFormatChanged: (format) {
              if (_calendarFormat != format) {
                setState(() {
                  _calendarFormat = format;
                });
              }
            },
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
            },
            calendarStyle: CalendarStyle(
              todayDecoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              selectedDecoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Divider(),

          // Leader View: Show Pending Shifts Section if any
          if (authUser.role == UserRole.leader)
            _buildLeaderApprovalSection(shifts, repo),

          Expanded(
            child: ListView.builder(
              itemCount: shifts.length,
              itemBuilder: (context, index) {
                final shift = shifts[index];
                final isMyShift = shift.userId == authUser.id;

                // Simple styling for Leader/Manager view
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isMyShift
                        ? Theme.of(context).colorScheme.tertiaryContainer
                        : Theme.of(context).colorScheme.surfaceContainerHighest,
                    child: Text(shift.userName[0]),
                  ),
                  title: Text(shift.userName),
                  subtitle: Text(
                    "${DateFormat.Hm().format(shift.startTime)} - ${DateFormat.Hm().format(shift.endTime)}",
                  ),
                  trailing:
                      (authUser.role == UserRole.leader &&
                          shift.status == ShiftStatus.approved)
                      ? const Icon(
                          Icons.check_circle,
                          color: Colors.blue,
                          size: 16,
                        )
                      : null,
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            _showShiftEntrySheet(context, date: _selectedDay ?? _focusedDay),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showShiftEntrySheet(BuildContext context, {DateTime? date}) {
    // Original picker for Leader/Manager
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Container(
        height: 200,
        color: Colors.white,
        child: const Center(child: Text("Leader Edit Mode")),
      ),
    );
  }
}

// End of file
