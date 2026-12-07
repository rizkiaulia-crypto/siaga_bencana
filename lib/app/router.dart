import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/dashboard/screens/home_screen.dart';
import '../features/dashboard/screens/multi_disaster_screen.dart';
import '../features/disaster_history/screens/disaster_history_screen.dart';
import '../features/offline/screens/offline_screen.dart';
import '../features/disaster_map/screens/disaster_map_screen.dart';
import '../features/early_warning/models/warning_model.dart';
import '../features/early_warning/screens/warning_detail_screen.dart';
import '../features/early_warning/screens/emergency_contacts_screen.dart';
import '../features/notification/screens/notification_settings_screen.dart';
import '../features/preparedness/screens/emergency_bag_screen.dart';
import '../features/preparedness/screens/evacuation_screen.dart';
import '../features/preparedness/screens/first_aid_screen.dart';
import '../features/preparedness/screens/hospital_screen.dart';
import '../features/preparedness/screens/preparedness_screen.dart';
import '../features/preparedness/screens/report_screen.dart';
import '../features/preparedness/screens/volcano_screen.dart';
import '../features/settings/screens/profile_screen.dart';
import '../features/sos/screens/sos_screen.dart';

class MainNavigationShell extends StatefulWidget {
  final Widget child;
  const MainNavigationShell({super.key, required this.child});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/home')) return 0;
    if (location.startsWith('/map')) return 1;
    if (location.startsWith('/disaster')) return 2;
    if (location.startsWith('/guide')) return 3;
    if (location.startsWith('/profile')) return 4;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/home');
        break;
      case 1:
        context.go('/map');
        break;
      case 2:
        context.go('/disaster');
        break;
      case 3:
        context.go('/guide');
        break;
      case 4:
        context.go('/profile');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF2563EB);

    return Scaffold(
      body: widget.child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _calculateSelectedIndex(context),
        onDestinationSelected: (index) => _onItemTapped(index, context),
        backgroundColor: Theme.of(context).cardColor,
        elevation: 8,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: primaryBlue),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map, color: primaryBlue),
            label: 'Peta',
          ),
          NavigationDestination(
            icon: Icon(Icons.show_chart),
            selectedIcon: Icon(Icons.show_chart, color: primaryBlue),
            label: 'Bencana',
          ),
          NavigationDestination(
            icon: Icon(Icons.book_outlined),
            selectedIcon: Icon(Icons.book, color: primaryBlue),
            label: 'Panduan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: primaryBlue),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

final GoRouter appRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    ShellRoute(
      builder: (context, state, child) => MainNavigationShell(child: child),
      routes: [
        GoRoute(
          path: '/home',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: HomeScreen()),
        ),
        GoRoute(
          path: '/map',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: DisasterMapScreen()),
        ),
        GoRoute(
          path: '/disaster',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: MultiDisasterScreen()),
        ),
        GoRoute(
          path: '/guide',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: PreparednessScreen()),
        ),
        GoRoute(
          path: '/profile',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: ProfileScreen()),
        ),
      ],
    ),
    GoRoute(
      path: '/sos',
      builder: (context, state) => const SosScreen(),
    ),
    GoRoute(
      path: '/warning',
      builder: (context, state) => WarningDetailScreen(
        warning: DisasterWarning(
          id: '',
          type: WarningType.lainnya,
          level: WarningLevel.aman,
          source: WarningSource.bmkg,
          title: 'Peringatan',
          description: '-',
          region: '-',
          publishedAt: DateTime.now(),
          safetySteps: [],
        ),
      ),
    ),
    GoRoute(
      path: '/notifikasi',
      builder: (context, state) => const NotificationSettingsScreen(),
    ),
    GoRoute(
      path: '/warning-detail',
      builder: (context, state) {
        final warning = state.extra as DisasterWarning?;
        return WarningDetailScreen(
          warning: warning ??
              DisasterWarning(
                id: '',
                type: WarningType.lainnya,
                level: WarningLevel.aman,
                source: WarningSource.bmkg,
                title: 'Peringatan',
                description: '-',
                region: '-',
                publishedAt: DateTime.now(),
                safetySteps: [],
              ),
        );
      },
    ),
    GoRoute(
      path: '/emergency-contacts',
      builder: (context, state) => const EmergencyContactsScreen(),
    ),
    GoRoute(
      path: '/evacuation',
      builder: (context, state) => const EvacuationScreen(),
    ),
    GoRoute(
      path: '/first-aid',
      builder: (context, state) => const FirstAidScreen(),
    ),
    GoRoute(
      path: '/emergency-bag',
      builder: (context, state) => const EmergencyBagScreen(),
    ),
    GoRoute(
      path: '/report',
      builder: (context, state) => const ReportScreen(),
    ),
    GoRoute(
      path: '/volcano',
      builder: (context, state) => const VolcanoScreen(),
    ),
    GoRoute(
      path: '/hospital',
      builder: (context, state) => const HospitalScreen(),
    ),
    GoRoute(
      path: '/offline',
      builder: (context, state) => const OfflineScreen(),
    ),
    GoRoute(
      path: '/history',
      builder: (context, state) => const DisasterHistoryScreen(),
    ),
  ],
);
