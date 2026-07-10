import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FirestoreService {
  static const String _studentsKey = 'students';
  static const String _attendanceKey = 'attendance';

  Future<void> saveStudent(Map<String, dynamic> studentData) async {
    final studentId = (studentData['studentId'] ?? studentData['regNo'])
        .toString();
    final normalized = {
      ...studentData,
      'studentId': studentId,
      'regNo': studentData['regNo']?.toString() ?? studentId,
      'email': studentData['email']?.toString() ?? '',
      'password': studentData['password']?.toString() ?? '',
      'name': studentData['name']?.toString() ?? '',
      'department': studentData['department']?.toString() ?? '',
      'section': studentData['section']?.toString() ?? '',
      'imageBase64': studentData['imageBase64']?.toString() ?? '',
      'imagePath': studentData['imagePath']?.toString() ?? '',
      'updatedAt': DateTime.now().toIso8601String(),
    };

    try {
      await FirebaseFirestore.instance
          .collection('students')
          .doc(studentId)
          .set(normalized, SetOptions(merge: true));
    } catch (_) {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getStringList(_studentsKey) ?? <String>[];

      final studentId = (studentData['studentId'] ?? studentData['regNo'])
          .toString();
      final normalized = {
        ...studentData,
        'studentId': studentId,
        'regNo': studentData['regNo']?.toString() ?? studentId,
        'email': studentData['email']?.toString() ?? '',
        'password': studentData['password']?.toString() ?? '',
        'name': studentData['name']?.toString() ?? '',
        'department': studentData['department']?.toString() ?? '',
        'section': studentData['section']?.toString() ?? '',
        'imageBase64': studentData['imageBase64']?.toString() ?? '',
        'imagePath': studentData['imagePath']?.toString() ?? '',
        'updatedAt': DateTime.now().toIso8601String(),
      };
      final nextStored = <String>[];
      var replaced = false;

      for (final entry in stored) {
        final decoded = jsonDecode(entry) as Map<String, dynamic>;
        final existingId = (decoded['studentId'] ?? decoded['regNo'])
            .toString();
        if (existingId == studentId) {
          nextStored.add(jsonEncode(normalized));
          replaced = true;
        } else {
          nextStored.add(entry);
        }
      }

      if (!replaced) {
        nextStored.add(jsonEncode(normalized));
      }

      stored
        ..clear()
        ..addAll(nextStored);
      await prefs.setStringList(_studentsKey, stored);
    }
  }

  Future<Map<String, dynamic>?> loadCurrentStudent() async {
    final prefs = await SharedPreferences.getInstance();
    final loggedInEmail = prefs.getString('logged_in_email')?.trim();

    if (loggedInEmail != null && loggedInEmail.isNotEmpty) {
      try {
        final queryByEmail = await FirebaseFirestore.instance
            .collection('students')
            .where('email', isEqualTo: loggedInEmail)
            .limit(1)
            .get();
        if (queryByEmail.docs.isNotEmpty) {
          return {
            ...queryByEmail.docs.first.data(),
            'id': queryByEmail.docs.first.id,
          };
        }
      } catch (_) {
        // Fall through to the local cache.
      }

      try {
        final queryByRegNo = await FirebaseFirestore.instance
            .collection('students')
            .where('regNo', isEqualTo: loggedInEmail)
            .limit(1)
            .get();
        if (queryByRegNo.docs.isNotEmpty) {
          return {
            ...queryByRegNo.docs.first.data(),
            'id': queryByRegNo.docs.first.id,
          };
        }
      } catch (_) {
        // Fall through to the local cache.
      }
    }

    final students = await loadStudents();
    if (students.isEmpty) {
      return null;
    }

    if (loggedInEmail != null && loggedInEmail.isNotEmpty) {
      for (final student in students) {
        final studentEmail = student['email']?.toString().trim();
        final studentRegNo = student['regNo']?.toString().trim();
        if (studentEmail == loggedInEmail || studentRegNo == loggedInEmail) {
          return student;
        }
      }
    }

    return students.last;
  }

  Future<List<Map<String, dynamic>>> loadStudents() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('students')
          .get();
      return snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
    } catch (_) {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getStringList(_studentsKey) ?? <String>[];
      return stored
          .map((value) => jsonDecode(value) as Map<String, dynamic>)
          .toList();
    }
  }

  Future<void> saveAttendance(Map<String, dynamic> attendanceData) async {
    try {
      await FirebaseFirestore.instance
          .collection('attendance')
          .add(attendanceData);
    } catch (_) {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getStringList(_attendanceKey) ?? <String>[];
      stored.add(jsonEncode(attendanceData));
      await prefs.setStringList(_attendanceKey, stored);
    }
  }

  Future<List<Map<String, dynamic>>> loadAttendance() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('attendance')
          .get();
      return snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
    } catch (_) {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getStringList(_attendanceKey) ?? <String>[];
      return stored
          .map((value) => jsonDecode(value) as Map<String, dynamic>)
          .toList();
    }
  }
}
