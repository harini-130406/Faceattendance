import 'package:flutter/material.dart';
import 'package:face_attendance_app/services/firestore_service.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _firestoreService = FirestoreService();
  List<Map<String, dynamic>> _attendance = [];

  @override
  void initState() {
    super.initState();
    _loadAttendance();
  }

  Future<void> _loadAttendance() async {
    final attendance = await _firestoreService.loadAttendance();
    if (!mounted) return;
    setState(() {
      _attendance = attendance;
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalClasses = _attendance.length;
    final presentCount = _attendance
        .where((record) => (record['status'] ?? '') == 'present')
        .length;
    final absentCount = totalClasses - presentCount;
    final percentage = totalClasses == 0
        ? 0.0
        : (presentCount / totalClasses) * 100;

    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.people),
                title: const Text('Total Classes'),
                trailing: Text('$totalClasses'),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.check_circle),
                title: const Text('Present Count'),
                trailing: Text('$presentCount'),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.cancel),
                title: const Text('Absent Count'),
                trailing: Text('$absentCount'),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.percent),
                title: const Text('Attendance %'),
                trailing: Text('${percentage.toStringAsFixed(1)}%'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
