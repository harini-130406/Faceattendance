import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FirestoreService {
  static const String _studentsKey = 'students';
  static const String _attendanceKey = 'attendance';

  Future<void> saveStudent(Map<String, dynamic> studentData) async {
    try {
      await FirebaseFirestore.instance.collection('students').add(studentData);
    } catch (_) {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getStringList(_studentsKey) ?? <String>[];
      stored.add(jsonEncode(studentData));
      await prefs.setStringList(_studentsKey, stored);
    }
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
