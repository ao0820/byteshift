import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../repositories/shift_repository.dart';
import '../../models/shift_model.dart';
import 'daily_gantt_chart_screen.dart';
import '../auth/login_screen.dart';

class ManagerMainPage extends StatefulWidget {
  const ManagerMainPage({super.key});

  @override
  State<ManagerMainPage> createState() => _ManagerMainPageState();
}

class _ManagerMainPageState extends State<ManagerMainPage> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  final ShiftRepository _repo = ShiftRepository();
  List<Shift> _allShifts = [];

  @override
  void initState() {
    super.initState();
    _refreshShifts();
  }

  void _refreshShifts() {
    setState(() {
      _allShifts = _repo.getAllShifts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange[50],
      appBar: AppBar(
        title: const Text('店長専用：店舗状況'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshShifts,
          ),
          TextButton(
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
            child: const Text(
              'Dashboard',
              style: TextStyle(color: Colors.black),
            ),
          ),
        ],
      ),
      body: TableCalendar<Shift>(
        firstDay: DateTime.utc(2020, 10, 16),
        lastDay: DateTime.utc(2030, 3, 14),
        focusedDay: _focusedDay,
        calendarFormat: _calendarFormat,
        eventLoader: (day) {
          return _allShifts
              .where(
                (s) =>
                    s.startTime.year == day.year &&
                    s.startTime.month == day.month &&
                    s.startTime.day == day.day &&
                    s.status == ShiftStatus.approved,
              )
              .toList();
        },
        onFormatChanged: (format) {
          setState(() {
            _calendarFormat = format;
          });
        },
        onPageChanged: (focusedDay) {
          _focusedDay = focusedDay;
        },
        onDaySelected: (selectedDay, focusedDay) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DailyGanttChartScreen(date: selectedDay),
            ),
          );
        },
        calendarBuilders: CalendarBuilders(
          markerBuilder: (context, date, events) {
            if (events.isEmpty) return null;
            return Positioned(
              right: 1,
              bottom: 1,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
                width: 16.0,
                height: 16.0,
                child: Center(
                  child: Text(
                    '${events.length}',
                    style: const TextStyle(color: Colors.white, fontSize: 10.0),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
