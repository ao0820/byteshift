import 'package:flutter/material.dart';
import '../auth/login_screen.dart';

import '../../repositories/shift_repository.dart';
import '../../repositories/mock_users.dart';
import '../../models/user_model.dart';
import '../shift/staff_shift_approval_screen.dart';

class LeaderMainPage extends StatefulWidget {
  const LeaderMainPage({super.key});

  @override
  State<LeaderMainPage> createState() => _LeaderMainPageState();
}

class _LeaderMainPageState extends State<LeaderMainPage> {
  final _shiftRepo = ShiftRepository();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[50], // Pale green background
      appBar: AppBar(
        title: const Text('Leader Home'),
        actions: [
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
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: MockUsers.staffUsers.length,
        itemBuilder: (context, index) {
          final user = MockUsers.staffUsers[index];
          final pendingShifts = _shiftRepo.getActionableShiftsByUserId(user.id);
          final hasPending = pendingShifts.isNotEmpty;

          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: hasPending ? Colors.red : Colors.grey[300],
                child: hasPending
                    ? Text(
                        '${pendingShifts.length}',
                        style: const TextStyle(color: Colors.white),
                      )
                    : const Icon(Icons.person, color: Colors.white),
              ),
              title: Text(user.name),
              subtitle: Text(hasPending ? '承認待ちシフトがあります' : '承認待ちなし'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        StaffShiftApprovalScreen(staffUser: user),
                  ),
                ).then((_) {
                  // Refresh on return (incase approvals changed)
                  setState(() {});
                });
              },
            ),
          );
        },
      ),
    );
  }
}
