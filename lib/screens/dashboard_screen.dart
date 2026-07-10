import 'package:face_attendance_app/services/auth_service.dart';
import 'package:face_attendance_app/services/password_reset_service.dart';
import 'package:flutter/material.dart';
import 'attendance_screen.dart';
import 'database_view_screen.dart';
import 'history_screen.dart';
import 'profile_screen.dart';
import 'report_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final authService = AuthService();
    await authService.signOut();
    if (!context.mounted) return;
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  Future<void> _forgotPassword(BuildContext context) async {
    final passwordResetService = PasswordResetService();
    final success = await passwordResetService.sendResetEmail();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Password reset email sent. Please check your inbox.'
              : 'Password reset could not be sent. Please use the registered email address or contact support.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final actions = <_DashboardAction>[
      _DashboardAction(
        title: 'Take Attendance',
        icon: Icons.camera_alt,
        destination: const AttendanceScreen(),
      ),
      _DashboardAction(
        title: 'Attendance History',
        icon: Icons.history,
        destination: const HistoryScreen(),
      ),
      _DashboardAction(
        title: 'Reports',
        icon: Icons.bar_chart,
        destination: const ReportScreen(),
      ),
      _DashboardAction(
        title: 'Database View',
        icon: Icons.storage,
        destination: const DatabaseViewScreen(),
      ),
      _DashboardAction(
        title: 'Profile',
        icon: Icons.person,
        destination: const ProfileScreen(),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: actions.map((action) {
                  return InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => action.destination,
                        ),
                      );
                    },
                    child: Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            action.icon,
                            size: 42,
                            color: Colors.blue.shade700,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            action.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            TextButton.icon(
              onPressed: () => _forgotPassword(context),
              icon: const Icon(Icons.lock_reset),
              label: const Text('Forgot Password?'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardAction {
  const _DashboardAction({
    required this.title,
    required this.icon,
    required this.destination,
  });

  final String title;
  final IconData icon;
  final Widget destination;
}
