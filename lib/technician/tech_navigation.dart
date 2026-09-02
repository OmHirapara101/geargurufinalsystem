import 'package:flutter/material.dart';
import 'tech_dashboard.dart';
import 'tasks_screen.dart';
import 'tech_calendar_screen.dart';
import 'profile_screen.dart';

class TechNavigation extends StatefulWidget {
  const TechNavigation({super.key});

  @override
  State<TechNavigation> createState() => _TechNavigationState();
}

class _TechNavigationState extends State<TechNavigation> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const TechDashboard(),
    const TasksScreen(),
    const TechCalendarScreen(),
    const ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF2563EB),
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        unselectedLabelStyle: const TextStyle(fontSize: 12),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.grid_view_rounded), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.build_outlined), label: 'Tasks'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month_outlined), label: 'Calendar'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}
