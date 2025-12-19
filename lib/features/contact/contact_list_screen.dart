import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/user_model.dart';
import '../../repositories/mock_repository.dart';
import '../auth/auth_provider.dart';

class ContactListScreen extends ConsumerWidget {
  const ContactListScreen({super.key});

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    // In Simulator this might fail or do nothing, so we wrap it
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      // Fallback for demo
      debugPrint("Could not launch $launchUri");
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Just needing the staff list which doesn't change often in this mock,
    // but good practice to watch if we added staff.
    // For now we can read the notifier since getAllStaff returns the static list.
    // But if we want to be safe:
    ref.watch(repositoryProvider);
    final repo = ref.read(repositoryProvider.notifier);
    final staffList = repo.getAllStaff();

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
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: staffList.length,
        separatorBuilder: (context, index) => const Divider(),
        itemBuilder: (context, index) {
          final user = staffList[index];
          // Mock phone number
          final phoneNumber = "090-0000-000$index";

          return ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.teal.shade50,
              child: const Icon(Icons.person, color: Colors.teal),
            ),
            title: Text(
              user.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(user.role.displayName),
            trailing: IconButton.filled(
              onPressed: () => _makePhoneCall(phoneNumber),
              icon: const Icon(Icons.call),
              style: IconButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
            onTap: () {
              // Show detail or just copy number
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("電話番号をコピーしました: $phoneNumber")),
              );
            },
          );
        },
      ),
    );
  }
}
