import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'data/repositories/health_repository.dart';
import 'features/home/screens/home_screen.dart';
import 'features/timeline/screens/timeline_screen.dart';
import 'features/health_hub/screens/health_hub_screen.dart';
import 'features/doctor_brief/screens/doctor_brief_hub_screen.dart';
import 'features/profile/screens/profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred portrait orientations for Android
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final themeProvider = ThemeProvider();
  final healthRepository = HealthRepository();

  runApp(CareBridgeApp(
    themeProvider: themeProvider,
    healthRepository: healthRepository,
  ));
}

class CareBridgeApp extends StatelessWidget {
  final ThemeProvider themeProvider;
  final HealthRepository healthRepository;

  const CareBridgeApp({
    super.key,
    required this.themeProvider,
    required this.healthRepository,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([themeProvider, healthRepository]),
      builder: (context, _) {
        return MaterialApp(
          title: AppStrings.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.themeMode,
          home: MainNavScaffold(
            repository: healthRepository,
            themeProvider: themeProvider,
          ),
        );
      },
    );
  }
}

class MainNavScaffold extends StatefulWidget {
  final HealthRepository repository;
  final ThemeProvider themeProvider;

  const MainNavScaffold({
    super.key,
    required this.repository,
    required this.themeProvider,
  });

  @override
  State<MainNavScaffold> createState() => _MainNavScaffoldState();
}

class _MainNavScaffoldState extends State<MainNavScaffold> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        repository: widget.repository,
        onNavigateToTimeline: () => setState(() => _currentIndex = 1),
      ),
      TimelineScreen(repository: widget.repository),
      HealthHubScreen(repository: widget.repository),
      DoctorBriefHubScreen(repository: widget.repository),
      ProfileScreen(repository: widget.repository),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.timeline_outlined),
            selectedIcon: Icon(Icons.timeline_rounded),
            label: 'Timeline',
          ),
          NavigationDestination(
            icon: Icon(Icons.health_and_safety_outlined),
            selectedIcon: Icon(Icons.health_and_safety_rounded),
            label: 'Health',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment_turned_in_rounded),
            label: 'Doctor Brief',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
