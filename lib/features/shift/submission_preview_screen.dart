import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/user_model.dart';
import '../../models/shift_model.dart';
import '../../repositories/shift_repository.dart';

class SubmissionPreviewScreen extends StatelessWidget {
  final List<Shift> draftShifts;
  final User currentUser;

  const SubmissionPreviewScreen({
    super.key,
    required this.draftShifts,
    required this.currentUser,
  });

  void _submitShifts(BuildContext context) {
    // Save all drafts to Main Repository
    final repo = ShiftRepository();
    for (final shift in draftShifts) {
      repo.addShift(shift);
    }

    // Show Success Dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text('提出完了'),
          content: const Text('シフトの提出が完了しました。\n店長の承認をお待ちください。'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Close dialog
                Navigator.pop(
                  context,
                  true,
                ); // Return 'true' to home to clear drafts
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('提出内容の確認')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              '以下の内容でシフトを提出しますか？',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: draftShifts.length,
              itemBuilder: (context, index) {
                final shift = draftShifts[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: ListTile(
                    leading: const Icon(
                      Icons.calendar_today,
                      color: Colors.blue,
                    ),
                    title: Text(
                      DateFormat('MM/dd (E)', 'ja').format(shift.startTime),
                    ),
                    subtitle: Text(
                      '${DateFormat('HH:mm').format(shift.startTime)} - ${DateFormat('HH:mm').format(shift.endTime)}',
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => _submitShifts(context),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                ),
                child: const Text(
                  '提出を完了する',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
