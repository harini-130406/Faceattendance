import 'package:flutter/material.dart';
import 'package:face_attendance_app/services/firestore_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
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
    return Scaffold(
      appBar: AppBar(title: const Text('Attendance History')),
      body: _attendance.isEmpty
          ? const Center(child: Text('No attendance marked yet.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _attendance.length,
              itemBuilder: (context, index) {
                final record = _attendance[index];
                final timestamp = record['date']?.toString() ?? 'Unknown date';
                final status = (record['status'] ?? 'unknown').toString();
                return Card(
                  child: ListTile(
                    leading: Icon(
                      status == 'present' ? Icons.check_circle : Icons.cancel,
                      color: status == 'present' ? Colors.green : Colors.red,
                    ),
                    title: Text(timestamp),
                    subtitle: Text('Status: ${status.toUpperCase()}'),
                  ),
                );
              },
            ),
    );
  }
}
