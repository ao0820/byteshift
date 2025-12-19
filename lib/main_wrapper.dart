import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/auth/auth_provider.dart';
import 'features/auth/login_screen.dart';
import 'features/contact/contact_list_screen.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/shift/shift_calendar_screen.dart';
import 'models/user_model.dart';

class MainWrapper extends ConsumerStatefulWidget {
  const MainWrapper({super.key});

  @override
  ConsumerState<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends ConsumerState<MainWrapper> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);

    if (user == null) {
      return const LoginScreen();
    }

    // Define tabs based on role
    final List<NavigationDestination> destinations = [];
    final List<Widget> screens = [];

    // Dashboard (Leader & Manager only)
    // if バイトリーダーの時にはこれを表示

    // if バイトスタッフの時にはこれを表示

    // if バイト店長の時にはこれを表示

    if (user.role == UserRole.leader || user.role == UserRole.manager) {
      destinations.add(
        const NavigationDestination(
          icon: Icon(Icons.dashboard_outlined),
          selectedIcon: Icon(Icons.dashboard),
          label: 'ダッシュボード',
        ),
      );
      screens.add(const DashboardScreen());
    }

    // Shift Calendar (Everyone)
    destinations.add(
      const NavigationDestination(
        icon: Icon(Icons.calendar_month_outlined),
        selectedIcon: Icon(Icons.calendar_month),
        label: 'シフト',
      ),
    );
    screens.add(const ShiftCalendarScreen());

    // Contacts (Leader & Manager only)
    if (user.role == UserRole.leader || user.role == UserRole.manager) {
      destinations.add(
        const NavigationDestination(
          icon: Icon(Icons.contacts_outlined),
          selectedIcon: Icon(Icons.contacts),
          label: 'スタッフ',
        ),
      );
      screens.add(const ContactListScreen());
    }

    // Correct index if it goes out of bounds when switching roles
    if (_currentIndex >= screens.length) {
      _currentIndex = 0;
    }

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: destinations,
      ),
    );
  }
}
