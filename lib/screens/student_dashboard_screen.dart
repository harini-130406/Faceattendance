import 'package:flutter/material.dart';
import 'package:face_attendance_app/services/firestore_service.dart';
import 'package:face_attendance_app/services/password_reset_service.dart';
import 'register_student_screen.dart';

class StudentDashboardScreen extends StatefulWidget {
  const StudentDashboardScreen({super.key});

  @override
  State<StudentDashboardScreen> createState() => _StudentDashboardScreenState();
}

class _StudentDashboardScreenState extends State<StudentDashboardScreen> {
  final _firestoreService = FirestoreService();
  final _passwordResetService = PasswordResetService();
  List<Map<String, dynamic>> _students = [];

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    final students = await _firestoreService.loadStudents();
    if (!mounted) return;
    setState(() {
      _students = students;
    });
  }

  Future<void> _forgotPassword() async {
    final success = await _passwordResetService.sendResetEmail();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Password reset email sent to ${PasswordResetService.supportEmail}.'
              : 'Unable to send reset email right now.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final latestStudent = _students.isNotEmpty ? _students.last : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Student Dashboard')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _DashboardCard(
                    title: 'Register Student',
                    icon: Icons.person_add_alt_1,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RegisterStudentScreen(),
                        ),
                      );
                    },
                  ),
                  _DashboardCard(
                    title: 'My Profile',
                    icon: Icons.person,
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        builder: (context) {
                          return Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'My Profile',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Name: ${latestStudent?['name'] ?? 'Not available'}',
                                ),
                                Text(
                                  'Register Number: ${latestStudent?['regNo'] ?? 'Not available'}',
                                ),
                                Text(
                                  'Department: ${latestStudent?['department'] ?? 'Not available'}',
                                ),
                                Text(
                                  'Section: ${latestStudent?['section'] ?? 'Not available'}',
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
            TextButton.icon(
              onPressed: _forgotPassword,
              icon: const Icon(Icons.lock_reset),
              label: const Text('Forgot Password?'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  const _DashboardCard({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: Colors.green.shade700),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
