import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../models/shift_model.dart';
import '../../repositories/mock_repository.dart';
import '../auth/auth_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the list to rebuild when it changes
    ref.watch(repositoryProvider);
    // Read the notifier to access methods
    final repo = ref.read(repositoryProvider.notifier);

    final now = DateTime.now();
    final todayShifts = repo
        .getShiftsForDate(now)
        .where((s) => s.status == ShiftStatus.approved)
        .toList();
    final unsubmittedStaff = repo.getUnsubmittedStaff();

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
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authProvider.notifier).logout(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Date
            Text(
              DateFormat('M月d日 (E)', 'ja').format(now),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),

            // Today's Attendance Card
            Text(
              "本日の出勤 (${todayShifts.length})",
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: todayShifts.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text("本日のシフトはありません"),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: todayShifts.length,
                      separatorBuilder: (context, index) =>
                          const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final shift = todayShifts[index];
                        final timeFmt = DateFormat('HH:mm');
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.primaryContainer,
                            child: Text(
                              shift.userName[0],
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                          title: Text(
                            shift.userName,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            "${timeFmt.format(shift.startTime)} - ${timeFmt.format(shift.endTime)}",
                          ),
                          trailing: const Chip(
                            label: Text('勤務中', style: TextStyle(fontSize: 10)),
                            backgroundColor: Colors.greenAccent,
                            padding: EdgeInsets.zero,
                          ),
                        );
                      },
                    ),
            ),

            const SizedBox(height: 24),

            // Unsubmitted List Card
            Text(
              "シフト未提出 (${unsubmittedStaff.length})",
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: unsubmittedStaff.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text("全員提出済みです！"),
                    )
                  : Column(
                      children: [
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: unsubmittedStaff.length,
                          separatorBuilder: (context, index) =>
                              const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final user = unsubmittedStaff[index];
                            return ListTile(
                              leading: const Icon(
                                Icons.warning_amber_rounded,
                                color: Colors.orange,
                              ),
                              title: Text(user.name),
                              trailing: TextButton(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text("${user.name}さんに催促を送りました"),
                                    ),
                                  );
                                },
                                child: const Text("催促"),
                              ),
                            );
                          },
                        ),
                        if (unsubmittedStaff.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text("全員に催促を送りました"),
                                    ),
                                  );
                                },
                                icon: const Icon(
                                  Icons.notifications_active_outlined,
                                ),
                                label: const Text("全員に催促"),
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
