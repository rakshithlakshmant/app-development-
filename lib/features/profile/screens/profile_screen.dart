import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../data/repositories/health_repository.dart';
import '../../settings/screens/settings_screen.dart';
import '../../emergency/screens/emergency_screen.dart';
import '../../caregiver/screens/caregiver_snapshot_screen.dart';

class ProfileScreen extends StatefulWidget {
  final HealthRepository repository;

  const ProfileScreen({super.key, required this.repository});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  void _editProfileDialog() {
    final patient = widget.repository.activeProfile;
    final nameCtrl = TextEditingController(text: patient.name);
    final ageCtrl = TextEditingController(text: patient.age.toString());
    final bloodCtrl = TextEditingController(text: patient.bloodGroup);
    final iceNameCtrl = TextEditingController(text: patient.emergencyContactName);
    final icePhoneCtrl = TextEditingController(text: patient.emergencyContactPhone);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Patient Profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Full Name')),
              const SizedBox(height: 10),
              TextField(controller: ageCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Age')),
              const SizedBox(height: 10),
              TextField(controller: bloodCtrl, decoration: const InputDecoration(labelText: 'Blood Group (e.g. O+, A+, B+)')),
              const SizedBox(height: 10),
              TextField(controller: iceNameCtrl, decoration: const InputDecoration(labelText: 'Emergency Contact Name')),
              const SizedBox(height: 10),
              TextField(controller: icePhoneCtrl, decoration: const InputDecoration(labelText: 'Emergency Contact Phone')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final age = int.tryParse(ageCtrl.text.trim()) ?? patient.age;
              widget.repository.updateProfile(
                patient.copyWith(
                  name: nameCtrl.text.trim(),
                  age: age,
                  bloodGroup: bloodCtrl.text.trim(),
                  emergencyContactName: iceNameCtrl.text.trim(),
                  emergencyContactPhone: icePhoneCtrl.text.trim(),
                ),
              );
              Navigator.pop(ctx);
              setState(() {});
            },
            child: const Text('Save Changes'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final patient = widget.repository.activeProfile;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SettingsScreen(repository: widget.repository),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          // Profile Header Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF134E4A), const Color(0xFF1E293B)]
                    : [const Color(0xFFCCFBF1), const Color(0xFFEFF6FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isDark ? const Color(0xFF0F766E) : const Color(0xFF99F6E4)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    patient.name.isNotEmpty ? patient.name.substring(0, 1).toUpperCase() : 'P',
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        patient.name,
                        style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${patient.age} years • ${patient.gender} • Blood: ${patient.bloodGroup}',
                        style: AppTypography.bodySmall.copyWith(
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.black26 : Colors.white70,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Profile: ${patient.relationship}',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primaryDark),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
                  tooltip: 'Edit Profile',
                  onPressed: _editProfileDialog,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Medical Details Section
          const Text('Health Information', style: AppTypography.titleMedium),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.cardDark : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ProfileRow(label: 'Blood Group', value: patient.bloodGroup, icon: Icons.bloodtype_rounded, color: AppColors.danger),
                const Divider(),
                _ProfileRow(
                  label: 'Known Allergies',
                  value: patient.allergies.isNotEmpty ? patient.allergies.join(', ') : 'None recorded',
                  icon: Icons.warning_amber_rounded,
                  color: AppColors.warning,
                ),
                const Divider(),
                _ProfileRow(
                  label: 'Chronic Conditions',
                  value: patient.chronicConditions.isNotEmpty ? patient.chronicConditions.join(', ') : 'None recorded',
                  icon: Icons.health_and_safety_outlined,
                  color: AppColors.primary,
                ),
                const Divider(),
                _ProfileRow(
                  label: 'Emergency Contact',
                  value: '${patient.emergencyContactName} (${patient.emergencyContactRelation})\n${patient.emergencyContactPhone}',
                  icon: Icons.contact_phone_outlined,
                  color: AppColors.secondary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Quick Navigation Links
          const Text('Features & Views', style: AppTypography.titleMedium),
          const SizedBox(height: 10),
          _ProfileNavTile(
            title: 'Emergency Medical ID',
            subtitle: '1-Tap SOS dialer and ICE medical card',
            icon: Icons.emergency_rounded,
            color: AppColors.emergencyRed,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => EmergencyScreen(repository: widget.repository)),
              );
            },
          ),
          const SizedBox(height: 8),
          _ProfileNavTile(
            title: 'Caregiver Health Snapshot',
            subtitle: 'Family health summaries and caregiver view',
            icon: Icons.family_restroom_rounded,
            color: AppColors.secondary,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => CaregiverSnapshotScreen(repository: widget.repository)),
              );
            },
          ),
          const SizedBox(height: 8),
          _ProfileNavTile(
            title: 'Settings & Demo Controls',
            subtitle: 'Theme switch, judging demo dataset, privacy notice',
            icon: Icons.tune_rounded,
            color: AppColors.primary,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => SettingsScreen(repository: widget.repository)),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _ProfileRow({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 12),
          SizedBox(
            width: 130,
            child: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileNavTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ProfileNavTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withAlpha(isDark ? 50 : 25),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                  Text(subtitle, style: AppTypography.bodySmall.copyWith(color: Colors.grey)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
