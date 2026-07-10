import 'dart:convert';
import 'dart:io';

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
              ? 'Password reset email sent. Please check your inbox.'
              : 'Password reset could not be sent. Please use the registered email address or contact support.',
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
                        isScrollControlled: true,
                        builder: (context) {
                          return Padding(
                            padding: const EdgeInsets.all(20),
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const Text(
                                    'My Profile',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  if (latestStudent?['imageBase64'] != null && latestStudent!['imageBase64'].toString().isNotEmpty) ...[
                                    ClipOval(
                                      child: Image.memory(
                                        base64Decode(latestStudent!['imageBase64']),
                                        width: 120,
                                        height: 120,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return const CircleAvatar(
                                            radius: 60,
                                            child: Icon(Icons.person, size: 60),
                                          );
                                        },
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                  ] else
                                    const CircleAvatar(
                                      radius: 60,
                                      child: Icon(Icons.person, size: 60),
                                    ),
                                  const SizedBox(height: 20),
                                  _ProfileDetail(
                                    label: 'Name',
                                    value: latestStudent?['name'] ?? 'Not available',
                                  ),
                                  _ProfileDetail(
                                    label: 'Register Number',
                                    value: latestStudent?['regNo'] ?? 'Not available',
                                  ),
                                  _ProfileDetail(
                                    label: 'Department',
                                    value: latestStudent?['department'] ?? 'Not available',
                                  ),
                                  _ProfileDetail(
                                    label: 'Section',
                                    value: latestStudent?['section'] ?? 'Not available',
                                  ),
                                  _ProfileDetail(
                                    label: 'Email',
                                    value: latestStudent?['email'] ?? 'Not available',
                                  ),
                                  const SizedBox(height: 20),
                                ],
                              ),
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

class _ProfileDetail extends StatelessWidget {
  const _ProfileDetail({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
