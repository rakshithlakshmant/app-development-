import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/repositories/health_repository.dart';
import '../../symptoms/screens/symptoms_screen.dart';
import '../../vitals/screens/vitals_screen.dart';
import '../../medications/screens/medications_screen.dart';
import '../../records/screens/records_screen.dart';

class HealthHubScreen extends StatelessWidget {
  final HealthRepository repository;

  const HealthHubScreen({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Health Information Hub'),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            labelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
            tabs: [
              Tab(icon: Icon(Icons.healing_rounded, size: 18), text: 'Symptoms'),
              Tab(icon: Icon(Icons.monitor_heart_rounded, size: 18), text: 'Vitals'),
              Tab(icon: Icon(Icons.medication_rounded, size: 18), text: 'Medications'),
              Tab(icon: Icon(Icons.folder_open_rounded, size: 18), text: 'Records Vault'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            SymptomsScreen(repository: repository),
            VitalsScreen(repository: repository),
            MedicationsScreen(repository: repository),
            RecordsScreen(repository: repository),
          ],
        ),
      ),
    );
  }
}
