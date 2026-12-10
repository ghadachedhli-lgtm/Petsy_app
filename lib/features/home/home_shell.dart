import 'package:flutter/material.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme.dart';
import '../bookings/my_bookings_screen.dart';
import '../grooming/find_grooming_screen.dart';
import '../vets/find_vet_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [
          FindVetScreen(),
          FindGroomingScreen(),
          MyBookingsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.skyLight,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.local_hospital_outlined),
            selectedIcon: Icon(Icons.local_hospital, color: AppColors.blue),
            label: AppStrings.navVets,
          ),
          NavigationDestination(
            icon: Icon(Icons.content_cut_outlined),
            selectedIcon: Icon(Icons.content_cut, color: AppColors.blue),
            label: AppStrings.navGrooming,
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_today_outlined),
            selectedIcon: Icon(Icons.calendar_today, color: AppColors.blue),
            label: AppStrings.navBookings,
          ),
        ],
      ),
    );
  }
}
