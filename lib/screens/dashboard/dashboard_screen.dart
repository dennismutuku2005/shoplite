import 'package:flutter/material.dart';
import 'package:shoplite/screens/dashboard/views/dashboard_view.dart';
import 'package:shoplite/screens/inventory/inventory_screen.dart';
import 'package:shoplite/screens/reports/reports_screen.dart';
import 'package:shoplite/screens/settings/settings_screen.dart';
import 'package:shoplite/screens/debtors/debtors_screen.dart';
import 'package:shoplite/theme/app_theme.dart';
import 'package:lucide_icons/lucide_icons.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  final List<Widget> _views = [
    const DashboardView(),
    const InventoryScreen(),
    const DebtorsScreen(),
    const ReportsScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _views,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Colors.grey.shade200)),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppTheme.primary,
          unselectedItemColor: AppTheme.textSecondary,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          unselectedLabelStyle: const TextStyle(fontSize: 12),
          elevation: 0,
          items: const [
            BottomNavigationBarItem(icon: Icon(LucideIcons.layoutGrid), label: 'Dashboard'),
            BottomNavigationBarItem(icon: Icon(LucideIcons.clipboardList), label: 'Inventory'),
            BottomNavigationBarItem(icon: Icon(LucideIcons.users), label: 'Debtors'),
            BottomNavigationBarItem(icon: Icon(LucideIcons.barChart2), label: 'Reports'),
            BottomNavigationBarItem(icon: Icon(LucideIcons.settings), label: 'Settings'),
          ],
        ),
      ),
    );
  }
}
