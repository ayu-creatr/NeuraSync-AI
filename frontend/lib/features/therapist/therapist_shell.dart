import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/app_logo.dart';
import '../auth/presentation/providers/auth_provider.dart';
import 'presentation/screens/patient_roster_screen.dart';
import 'presentation/screens/therapist_analytics_screen.dart';

class TherapistShell extends ConsumerStatefulWidget {
  const TherapistShell({super.key});

  @override
  ConsumerState<TherapistShell> createState() => _TherapistShellState();
}

class _TherapistShellState extends ConsumerState<TherapistShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);

    final List<Widget> pages = [
      const PatientRosterScreen(),
      const TherapistAnalyticsScreen(),
      const _TherapistProfilePlaceholderScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset(AppLogo.assetPath, fit: BoxFit.contain),
        ),
        title: Text('Therapist Portal — Dr. ${authState.user?.fullName ?? "Jenkins"}'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authNotifierProvider.notifier).logout(),
          ),
        ],
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.groups_outlined),
            activeIcon: Icon(Icons.groups_rounded),
            label: 'Patient Roster',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics_outlined),
            activeIcon: Icon(Icons.analytics_rounded),
            label: 'Clinic Analytics',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _TherapistAnalyticsPlaceholderScreen extends StatelessWidget {
  const _TherapistAnalyticsPlaceholderScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.query_stats_rounded, size: 64, color: AppColors.primary),
            SizedBox(height: 16),
            Text('Clinic Population Analytics', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('Overall clinic compliance: 87.4% • Active patients: 12', style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _TherapistProfilePlaceholderScreen extends StatelessWidget {
  const _TherapistProfilePlaceholderScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.badge_outlined, size: 64, color: AppColors.primary),
            SizedBox(height: 16),
            Text('Dr. Sarah Jenkins, PT', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('License # PT-98234 • St. Jude Neurorehabilitation Clinic', style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}
