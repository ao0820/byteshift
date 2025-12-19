import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/user_model.dart';
import '../home/leader_main_page.dart';
import '../home/manager_main_page.dart';
import '../home/staff_main_page.dart';
import '../../repositories/mock_users.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  UserRole? _selectedRole;
  final _passwordController = TextEditingController();
  final _idController = TextEditingController(); // New ID controller
  String? _errorMessage;

  void _handleLogin() {
    setState(() {
      _errorMessage = null;
    });

    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      // Staff Authentication
      if (_selectedRole == UserRole.staff) {
        final user = MockUsers.authenticateStaff(
          _idController.text,
          _passwordController.text,
        );
        if (user != null) {
          // Success: Navigate to Staff Main Page with User object
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => StaffMainPage(currentUser: user),
            ),
          );
        } else {
          setState(() {
            _errorMessage = 'IDまたはパスワードが違います';
          });
        }
        return;
      }

      // Leader / Manager Authentication (Existing "Pass: 1" / "Pass: 3" logic)
      String expectedPassword = '';
      switch (_selectedRole) {
        case UserRole.leader:
          expectedPassword = '1';
          break;
        case UserRole.manager:
          expectedPassword = '3';
          break;
        default:
          return;
      }

      if (_passwordController.text == expectedPassword) {
        // ref.read(authProvider.notifier).login(_selectedRole!); // Removed Riverpod login

        Widget nextScreen;
        switch (_selectedRole) {
          case UserRole.leader:
            nextScreen = const LeaderMainPage();
            break;
          case UserRole.manager:
            nextScreen = const ManagerMainPage();
            break;
          default:
            // Should not happen if validation works, but fallback to login
            return;
        }

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => nextScreen),
        );
      } else {
        setState(() {
          _errorMessage = 'パスワードが違います';
        });
      }
    }
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _idController.dispose(); // Dispose ID controller
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.access_time_filled,
                  size: 80,
                  color: Color(0xFF006C5F),
                ),
                const SizedBox(height: 24),
                Text(
                  'バイトシフト',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF006C5F),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'シフト管理をシンプルに',
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: Colors.grey[600]),
                ),
                const SizedBox(height: 48),
                Text(
                  'ログインする役割を選択',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<UserRole>(
                  decoration: const InputDecoration(
                    labelText: '役割',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  items: UserRole.values.map((role) {
                    return DropdownMenuItem(
                      value: role,
                      child: Text(role.displayName),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedRole = value;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return '役割を選択してください';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Show ID Field ONLY for Staff
                if (_selectedRole == UserRole.staff) ...[
                  TextFormField(
                    controller: _idController,
                    decoration: const InputDecoration(
                      labelText: 'スタッフID (例: user_a)',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    validator: (value) {
                      if (_selectedRole == UserRole.staff &&
                          (value == null || value.isEmpty)) {
                        return 'IDを入力してください';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                ],

                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'パスワード',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'パスワードを入力してください';
                    }
                    return null;
                  },
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _handleLogin,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text(
                    'ログイン',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
