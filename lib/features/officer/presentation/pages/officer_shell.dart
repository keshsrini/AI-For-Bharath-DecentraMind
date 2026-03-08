import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/constants/app_colors.dart';

class OfficerShell extends StatefulWidget {
  const OfficerShell({super.key});

  @override
  State<OfficerShell> createState() => _OfficerShellState();
}

class _OfficerShellState extends State<OfficerShell> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    OfficerDashboardPage(),
    OfficerMapPage(),
    AssignedComplaintsPage(),
    OfficerProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.officerAccent,
        unselectedItemColor: AppColors.textSecondary,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.dashboard),
            label: 'dashboard'.tr(),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.map),
            label: 'map'.tr(),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.assignment),
            label: 'assigned'.tr(),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person),
            label: 'profile'.tr(),
          ),
        ],
      ),
    );
  }
}

class OfficerDashboardPage extends StatelessWidget {
  const OfficerDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('dashboard'.tr())),
      body: const Center(child: Text('Officer Dashboard - SLA Summary')),
    );
  }
}

class OfficerMapPage extends StatelessWidget {
  const OfficerMapPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('map'.tr())),
      body: const Center(child: Text('Complaint Heatmap')),
    );
  }
}

class AssignedComplaintsPage extends StatelessWidget {
  const AssignedComplaintsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('assigned'.tr())),
      body: const Center(child: Text('Assigned Complaints with Action Panel')),
    );
  }
}

class OfficerProfilePage extends StatelessWidget {
  const OfficerProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('profile'.tr())),
      body: const Center(child: Text('Officer Profile')),
    );
  }
}
