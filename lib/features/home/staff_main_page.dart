import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../models/user_model.dart';
import '../../models/shift_model.dart';
import '../../repositories/shift_repository.dart';
import '../auth/login_screen.dart';
import '../shift/submission_preview_screen.dart';

class StaffMainPage extends StatefulWidget {
  final User currentUser;

  const StaffMainPage({super.key, required this.currentUser});

  @override
  State<StaffMainPage> createState() => _StaffMainPageState();
}

class _StaffMainPageState extends State<StaffMainPage> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  final ShiftRepository _repository = ShiftRepository();

  // Local drafts (not yet committed to Main Repository as 'pending', or technically they are pending but waiting for "Submit Batch")
  // Actually, per requirement "Submit Preview", we should keep them local mostly.
  // But for simplicity, we can store them in a local list and only push to Repo on "Submit".
  final List<Shift> _draftShifts = [];

  // Get shifts from repository for markers
  List<Shift> _myShifts = [];

  @override
  void initState() {
    super.initState();
    _loadShifts();
  }

  void _loadShifts() {
    setState(() {
      _myShifts = _repository.getShiftsByUserId(widget.currentUser.id);
    });
  }

  List<Shift> _getShiftsForDay(DateTime day) {
    // Combine Repository shifts + Local Drafts for display
    final shifts = [..._myShifts, ..._draftShifts];
    return shifts.where((shift) {
      return isSameDay(shift.startTime, day);
    }).toList();
  }

  Future<void> _onDaySelected(DateTime selectedDay, DateTime focusedDay) async {
    if (!isSameDay(_selectedDay, selectedDay)) {
      setState(() {
        _selectedDay = selectedDay;
        _focusedDay = focusedDay;
      });

      // Constraint: Check if shift already exists (either in repo or local draft)
      final existingShifts = _getShiftsForDay(selectedDay);
      if (existingShifts.isNotEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('すでにシフトが入力されています')));
        return;
      }

      // Show Time Input Dialog for NEW shift
      await _showTimeInputDialog(selectedDay);
    }
  }

  Future<void> _showTimeInputDialog(DateTime date, {Shift? draftShift}) async {
    TimeOfDay? start = draftShift != null
        ? TimeOfDay.fromDateTime(draftShift.startTime)
        : const TimeOfDay(hour: 9, minute: 0);
    TimeOfDay? end = draftShift != null
        ? TimeOfDay.fromDateTime(draftShift.endTime)
        : const TimeOfDay(hour: 17, minute: 0);

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            '${DateFormat('MM/dd').format(date)} シフト${draftShift != null ? "編集" : "入力"}',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('開始時間'),
                trailing: Text(start!.format(context)),
                onTap: () async {
                  final t = await showTimePicker(
                    context: context,
                    initialTime: start!,
                  );
                  if (t != null) {
                    start = t;
                    (context as Element).markNeedsBuild();
                  }
                },
              ),
              ListTile(
                title: const Text('終了時間'),
                trailing: Text(end!.format(context)),
                onTap: () async {
                  final t = await showTimePicker(
                    context: context,
                    initialTime: end!,
                  );
                  if (t != null) end = t;
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('キャンセル'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(context);
                if (draftShift != null) {
                  _updateDraftShift(draftShift, date, start!, end!);
                } else {
                  _addDraftShift(date, start!, end!);
                }
              },
              child: Text(draftShift != null ? '更新' : '追加'),
            ),
          ],
        );
      },
    );
  }

  void _addDraftShift(DateTime date, TimeOfDay start, TimeOfDay end) {
    final startTime = DateTime(
      date.year,
      date.month,
      date.day,
      start.hour,
      start.minute,
    );
    final endTime = DateTime(
      date.year,
      date.month,
      date.day,
      end.hour,
      end.minute,
    );

    final newShift = Shift(
      id: const Uuid().v4(),
      userId: widget.currentUser.id,
      userName: widget.currentUser.name,
      startTime: startTime,
      endTime: endTime,
      status: ShiftStatus.pending,
    );

    setState(() {
      _draftShifts.add(newShift);
    });
  }

  void _updateDraftShift(
    Shift oldShift,
    DateTime date,
    TimeOfDay start,
    TimeOfDay end,
  ) {
    final startTime = DateTime(
      date.year,
      date.month,
      date.day,
      start.hour,
      start.minute,
    );
    final endTime = DateTime(
      date.year,
      date.month,
      date.day,
      end.hour,
      end.minute,
    );

    setState(() {
      final index = _draftShifts.indexOf(oldShift);
      if (index != -1) {
        _draftShifts[index] = Shift(
          id: oldShift.id,
          userId: oldShift.userId,
          userName: oldShift.userName,
          startTime: startTime,
          endTime: endTime,
          status: ShiftStatus.pending,
        );
      }
    });
  }

  void _requestChange(Shift shift) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('変更依頼'),
          content: const Text('このシフトの変更依頼をリーダーへ送信しますか？'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('キャンセル'),
            ),
            FilledButton(
              onPressed: () {
                _repository.updateStatus(shift.id, ShiftStatus.changeRequested);
                Navigator.pop(context);
                _loadShifts();
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('変更依頼を送信しました')));
              },
              child: const Text('送信'),
            ),
          ],
        );
      },
    );
  }

  // ... _goToSubmissionPreview implementation ...
  void _goToSubmissionPreview() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SubmissionPreviewScreen(
          draftShifts: _draftShifts,
          currentUser: widget.currentUser,
        ),
      ),
    );

    if (result == true) {
      setState(() {
        _draftShifts.clear();
      });
      _loadShifts();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.lightBlue[50], // Pale blue background
      appBar: AppBar(
        title: Text('こんにちは、${widget.currentUser.name}さん'),
        actions: [
          if (_draftShifts.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: FilledButton.icon(
                onPressed: _goToSubmissionPreview,
                icon: const Icon(Icons.send),
                label: const Text('提出'), // "Submit" button
                style: FilledButton.styleFrom(backgroundColor: Colors.orange),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          TableCalendar<Shift>(
            firstDay: DateTime.utc(2020, 10, 16),
            lastDay: DateTime.utc(2030, 3, 14),
            focusedDay: _focusedDay,
            calendarFormat: _calendarFormat,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: _onDaySelected,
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
            eventLoader: _getShiftsForDay,
            calendarStyle: const CalendarStyle(
              markerDecoration: BoxDecoration(
                color: Colors.blue,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const Divider(),
          Expanded(
            child: ListView(
              children: _getShiftsForDay(_selectedDay ?? _focusedDay).map((
                shift,
              ) {
                final isDraft = _draftShifts.contains(shift);
                String statusText = '';
                Color statusColor = Colors.grey;

                if (isDraft) {
                  statusText = '未提出（ドラフト）';
                  statusColor = Colors.orange;
                } else {
                  switch (shift.status) {
                    case ShiftStatus.approved:
                      statusText = '✅ 承認済み';
                      statusColor = Colors.green;
                      break;
                    case ShiftStatus.pending:
                      statusText = '⏳ 確認中';
                      statusColor = Colors.grey;
                      break;
                    case ShiftStatus.changeRequested:
                      statusText = '🔄 変更依頼中';
                      statusColor = Colors.purple;
                      break;
                    default:
                      statusText = 'その他';
                  }
                }

                return ListTile(
                  title: Text(
                    '${DateFormat('HH:mm').format(shift.startTime)} - ${DateFormat('HH:mm').format(shift.endTime)}',
                  ),
                  subtitle: Text(
                    statusText,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  trailing: isDraft
                      ? IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () {
                            setState(() {
                              _draftShifts.remove(shift);
                            });
                          },
                        )
                      : (shift.status == ShiftStatus.approved ||
                            shift.status == ShiftStatus.pending)
                      ? TextButton(
                          onPressed: () => _requestChange(shift),
                          child: const Text('変更依頼'),
                        )
                      : null,
                  onTap: isDraft
                      ? () => _showTimeInputDialog(
                          shift.startTime,
                          draftShift: shift,
                        )
                      : null,
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
