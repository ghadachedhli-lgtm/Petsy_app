import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme.dart';
import '../../providers/home_tab_provider.dart';
import '../bookings/my_bookings_screen.dart';
import '../profile/profile_screen.dart';
import '../services/services_map_screen.dart';
import 'home_screen.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    final tabProvider = context.watch<HomeTabProvider>();
    final index = tabProvider.index;

    return PopScope(
      canPop: index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && index != 0) {
          tabProvider.setIndex(0);
        }
      },
      child: Scaffold(
        extendBody: true,
        body: IndexedStack(
          index: index,
          children: const [
            HomeScreen(),
            ServicesMapScreen(),
            MyBookingsScreen(),
            ProfileScreen(),
          ],
        ),
        bottomNavigationBar: _FloatingPillNavBar(
          selectedIndex: index,
          onSelect: tabProvider.setIndex,
        ),
      ),
    );
  }
}

class _FloatingPillNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const _FloatingPillNavBar({
    required this.selectedIndex,
    required this.onSelect,
  });

  static const _items = [
    (icon: Icons.home_rounded, label: AppStrings.navHome),
    (icon: Icons.explore_rounded, label: AppStrings.navServices),
    (icon: Icons.calendar_today_rounded, label: AppStrings.navBookings),
    (icon: Icons.person_rounded, label: AppStrings.navProfile),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: AppColors.line),
            boxShadow: const [
              BoxShadow(
                color: Color(0x18000000),
                blurRadius: 20,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < _items.length; i++)
                _NavPillItem(
                  icon: _items[i].icon,
                  label: _items[i].label,
                  selected: i == selectedIndex,
                  onTap: () => onSelect(i),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavPillItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavPillItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: selected ? 16 : 14,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.blue : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 22,
              color: selected ? AppColors.inkInverse : AppColors.inkSecondary,
            ),
            if (selected) ...[
              const SizedBox(width: 7),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.inkInverse,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
