import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/shift_model.dart';
// import '../../models/user_model.dart'; // Unused
import '../../repositories/mock_repository.dart';
import '../auth/auth_provider.dart';

class StaffShiftListScreen extends ConsumerWidget {
  const StaffShiftListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. Safe User Access
    final authUser = ref.watch(authProvider);
    // final userName = authUser?.name ?? "テストスタッフ";
    final userName = authUser?.name ?? "テストスタッフ";

    // 2. Safe Data Conversion (Model -> String Map)
    final allShifts = ref.watch(repositoryProvider);
    final userId = authUser?.id ?? '99';
    final myShiftModels = allShifts.where((s) => s.userId == userId).toList();

    // Convert to Pure Strings for View Safety
    List<Map<String, String>> displayList = myShiftModels.map((s) {
      final dateStr = "${s.startTime.month}/${s.startTime.day}";
      final timeStr =
          "${s.startTime.hour}:${s.startTime.minute.toString().padLeft(2, '0')} - ${s.endTime.hour}:${s.endTime.minute.toString().padLeft(2, '0')}";

      String statusStr = "確認中";
      if (s.status == ShiftStatus.approved) {
        statusStr = "承認済み ✅";
      } else if (s.status == ShiftStatus.rejected) {
        statusStr = "調整不可 ❌";
      }

      return {"date": dateStr, "time": timeStr, "status": statusStr};
    }).toList();

    // 3. Guaranteed Fixed Data (Fallback)
    if (displayList.isEmpty) {
      displayList = [
        {"date": "12/20", "time": "10:00-15:00", "status": "確認中"},
        {"date": "12/21", "time": "17:00-22:00", "status": "承認済み ✅"},
      ];
    }

    return Scaffold(
      appBar: AppBar(
        title: InkWell(
          onTap: () {
            ref.read(authProvider.notifier).logout();
          },
          child: const Text(
            'Dashboard',
            style: TextStyle(
              decoration: TextDecoration.underline,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "こんにちは、$userNameさん",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 30),

              const Text(
                "【シフト一覧】",
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
              const SizedBox(height: 10),

              ...displayList.map((item) {
                final isApproved = item["status"]!.contains("承認済み");
                final isRejected = item["status"]!.contains("調整不可");

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  elevation: 2,
                  child: ListTile(
                    title: Text(
                      "${item['date']}  ${item['time']}",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      item['status'] ?? "",
                      style: TextStyle(
                        color: isRejected
                            ? Colors.red
                            : (isApproved ? Colors.green : Colors.grey),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          showDialog(
            context: context,
            builder: (ctx) {
              return AlertDialog(
                title: const Text("シフト提出"),
                content: const TextField(
                  decoration: InputDecoration(hintText: "例: 12/25 10:00-18:00"),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text("キャンセル"),
                  ),
                  FilledButton(
                    onPressed: () {
                      // Safe Add Logic
                      final now = DateTime.now();
                      final newShift = Shift(
                        id: now.millisecondsSinceEpoch.toString(),
                        userId: userId,
                        userName: userName,
                        startTime: now.add(const Duration(days: 1)),
                        endTime: now.add(const Duration(days: 1, hours: 5)),
                        status: ShiftStatus.pending,
                      );
                      ref.read(repositoryProvider.notifier).addShift(newShift);

                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("提出しました (仮登録)")),
                      );
                    },
                    child: const Text("送信"),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
