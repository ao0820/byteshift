import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/shift_model.dart';
import '../../repositories/shift_repository.dart';

class BatchApprovalScreen extends StatelessWidget {
  final List<Shift> selectedShifts;

  const BatchApprovalScreen({super.key, required this.selectedShifts});

  void _confirmApproval(BuildContext context) {
    final repo = ShiftRepository();
    for (final shift in selectedShifts) {
      repo.updateStatus(shift.id, ShiftStatus.approved);
    }

    // Show Success Dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text('一括承認完了'),
          content: Text('${selectedShifts.length}件のシフトを承認しました。'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Close dialog
                Navigator.pop(
                  context,
                  true,
                ); // Return 'true' to approval list (or even further up)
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
      appBar: AppBar(title: const Text('承認内容の最終確認')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              '以下のシフトを一括で承認しますか？',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: selectedShifts.length,
              itemBuilder: (context, index) {
                final shift = selectedShifts[index];
                final isChangeRequest =
                    shift.status == ShiftStatus.changeRequested;
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: ListTile(
                    leading: Icon(
                      isChangeRequest
                          ? Icons.edit_calendar
                          : Icons.calendar_today,
                      color: isChangeRequest ? Colors.purple : Colors.blue,
                    ),
                    title: Text(
                      '${shift.userName} (${DateFormat('MM/dd').format(shift.startTime)})',
                    ),
                    subtitle: Text(
                      '${DateFormat('HH:mm').format(shift.startTime)} - ${DateFormat('HH:mm').format(shift.endTime)}'
                      '${isChangeRequest ? "\n(変更依頼)" : ""}',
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
                onPressed: () => _confirmApproval(context),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.green, // Approve color
                  foregroundColor: Colors.white,
                ),
                child: const Text(
                  '承認を確定する',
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
