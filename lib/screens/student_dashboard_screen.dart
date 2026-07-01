import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:face_attendance_app/services/firestore_service.dart';
import 'package:face_attendance_app/services/image_compare_service.dart';
import 'package:face_attendance_app/services/password_reset_service.dart';
import 'register_student_screen.dart';
import 'student_profile_screen.dart';

class StudentDashboardScreen extends StatefulWidget {
  const StudentDashboardScreen({super.key});

  @override
  State<StudentDashboardScreen> createState() => _StudentDashboardScreenState();
}

class _StudentDashboardScreenState extends State<StudentDashboardScreen> {
  final _firestoreService = FirestoreService();
  final _passwordResetService = PasswordResetService();
  final _imageComparisonService = ImageComparisonService();
  String _studentName = '';
  String _department = '';
  String _section = '';
  String _profileImageBase64 = '';
  bool _hasStudent = false;
  bool _isComparing = false;
  String _comparisonResult = '';

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    final student = await _firestoreService.loadCurrentStudent();
    if (!mounted) return;
    setState(() {
      _hasStudent = student != null;
      _studentName = (student?['name'] ?? '').toString();
      _department = (student?['department'] ?? '').toString();
      _section = (student?['section'] ?? '').toString();
      _profileImageBase64 = (student?['imageBase64'] ?? '').toString();
    });
  }

  Future<void> _compareWithClassPhotos() async {
    if (_profileImageBase64.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Capture or save a profile photo first.')),
      );
      return;
    }

    setState(() {
      _isComparing = true;
      _comparisonResult = 'Comparing your profile with the class photos...';
    });

    try {
      final students = await _firestoreService.loadStudents();
      final studentImage = base64Decode(_profileImageBase64);
      final studentFeatures = studentImage.take(64).toList();
      double bestMatch = 0;

      for (final student in students) {
        final candidateBase64 = (student['imageBase64'] ?? '').toString();
        if (candidateBase64.isEmpty || candidateBase64 == _profileImageBase64) {
          continue;
        }
        final candidateImage = base64Decode(candidateBase64);
        final candidateFeatures = candidateImage.take(64).toList();
        final similarity = _imageComparisonService.calculateSimilarity(
          studentFeatures.map((value) => value.toInt()).toList(),
          candidateFeatures.map((value) => value.toInt()).toList(),
        );
        if (similarity > bestMatch) {
          bestMatch = similarity;
        }
      }

      if (!mounted) return;
      setState(() {
        _isComparing = false;
        _comparisonResult = bestMatch >= 80
            ? 'Likely match found with the class photos (${bestMatch.toStringAsFixed(1)}%).'
            : 'No strong match found with the class photos (${bestMatch.toStringAsFixed(1)}%).';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isComparing = false;
        _comparisonResult = 'Comparison could not be completed right now.';
      });
    }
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
    return Scaffold(
      appBar: AppBar(title: const Text('Student Dashboard')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_hasStudent)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      'Welcome back, $_studentName',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (_department.isNotEmpty || _section.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        'Department: $_department • Section: $_section',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ),
                ],
              ),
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
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const StudentProfileScreen(),
                        ),
                      );
                    },
                  ),
                  _DashboardCard(
                    title: 'Compare Photo',
                    icon: Icons.compare,
                    onTap: _compareWithClassPhotos,
                  ),
                ],
              ),
            ),
            if (_comparisonResult.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  _isComparing ? 'Comparing...' : _comparisonResult,
                  style: TextStyle(
                    color: _comparisonResult.contains('Likely')
                        ? Colors.green.shade700
                        : Colors.grey.shade700,
                  ),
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
