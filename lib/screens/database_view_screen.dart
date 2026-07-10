import 'dart:convert';

import 'package:face_attendance_app/services/firestore_service.dart';
import 'package:flutter/material.dart';

class DatabaseViewScreen extends StatefulWidget {
  const DatabaseViewScreen({super.key});

  @override
  State<DatabaseViewScreen> createState() => _DatabaseViewState();
}

class _DatabaseViewState extends State<DatabaseViewScreen> {
  final _firestoreService = FirestoreService();
  List<Map<String, dynamic>> _students = [];
  List<Map<String, dynamic>> _attendance = [];
  bool _isLoading = true;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final students = await _firestoreService.loadStudents();
    final attendance = await _firestoreService.loadAttendance();
    if (!mounted) return;
    setState(() {
      _students = students;
      _attendance = attendance;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Database View'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildTabBar(),
                Expanded(
                  child: _selectedTab == 0
                      ? _buildStudentsList()
                      : _buildAttendanceList(),
                ),
              ],
            ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildTabButton('Students', 0),
          ),
          Expanded(
            child: _buildTabButton('Attendance', 1),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(String label, int index) {
    final isSelected = _selectedTab == index;
    return InkWell(
      onTap: () => setState(() => _selectedTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          border: isSelected
              ? const Border(bottom: BorderSide(color: Colors.blue, width: 2))
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.blue : Colors.grey.shade700,
          ),
        ),
      ),
    );
  }

  Widget _buildStudentsList() {
    if (_students.isEmpty) {
      return const Center(
        child: Text('No students in database'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _students.length,
      itemBuilder: (context, index) {
        final student = _students[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ExpansionTile(
            title: Text(
              student['name'] ?? 'Unknown',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '${student['regNo'] ?? 'N/A'} • ${student['department'] ?? 'N/A'}',
            ),
            leading: student['imageBase64'] != null && student['imageBase64'].toString().isNotEmpty
                ? CircleAvatar(
                    backgroundImage: MemoryImage(
                      base64Decode(student['imageBase64']),
                    ),
                    radius: 25,
                    backgroundColor: Colors.grey.shade200,
                  )
                : const CircleAvatar(
                    child: Icon(Icons.person),
                    radius: 25,
                  ),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailRow('Student ID', student['studentId']),
                    _buildDetailRow('Name', student['name']),
                    _buildDetailRow('Register Number', student['regNo']),
                    _buildDetailRow('Email', student['email']),
                    _buildDetailRow('Department', student['department']),
                    _buildDetailRow('Section', student['section']),
                    _buildDetailRow('Updated', student['updatedAt']),
                    if (student['imageBase64'] != null && student['imageBase64'].toString().isNotEmpty) ...[
                      const SizedBox(height: 12),
                      const Text('Face Image:',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(
                          base64Decode(student['imageBase64']),
                          height: 150,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              height: 150,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Center(
                                child: Icon(Icons.broken_image, size: 50, color: Colors.grey),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAttendanceList() {
    if (_attendance.isEmpty) {
      return const Center(
        child: Text('No attendance records in database'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _attendance.length,
      itemBuilder: (context, index) {
        final record = _attendance[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: Icon(
              Icons.check_circle,
              color: Colors.green,
            ),
            title: Text(
              record['matchedStudentName'] ?? 'Unknown Student',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Date: ${record['date'] ?? 'N/A'}'),
                Text('Reg No: ${record['regNo'] ?? 'N/A'}'),
                Text('Department: ${record['department'] ?? 'N/A'}'),
              ],
            ),
            trailing: Text(
              record['status'] ?? 'present',
              style: TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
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
              value?.toString() ?? 'N/A',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
