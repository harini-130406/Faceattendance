import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String supportEmail = 'proconnect795@gmail.com';

  static bool matchesStudentCredentials({
    required Map<String, dynamic> student,
    required String identifier,
    required String password,
  }) {
    final trimmedIdentifier = identifier.trim();
    final trimmedPassword = password.trim();
    final savedPassword = student['password']?.toString().trim() ?? '';
    final savedEmail = student['email']?.toString().trim() ?? '';
    final savedRegNo = student['regNo']?.toString().trim() ?? '';

    if (trimmedIdentifier.isEmpty || trimmedPassword.isEmpty) {
      return false;
    }

    return (savedEmail == trimmedIdentifier ||
            savedRegNo == trimmedIdentifier) &&
        savedPassword == trimmedPassword;
  }

  Future<bool> requestPasswordReset([String email = supportEmail]) async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim());
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String role,
    Map<String, dynamic>? additionalData,
  }) async {
    final trimmedEmail = email.trim();
    final trimmedPassword = password.trim();

    if (trimmedEmail.isEmpty || trimmedPassword.isEmpty) {
      return false;
    }

    if (trimmedPassword.length < 6) {
      return false;
    }

    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: trimmedEmail,
        password: trimmedPassword,
      );
    } catch (e) {
      // Firebase failed, try local storage fallback
      print('Firebase Auth failed: $e');
      
      // Store faculty data locally
      if (role == 'faculty' && additionalData != null) {
        final prefs = await SharedPreferences.getInstance();
        final facultyList = prefs.getStringList('faculty') ?? <String>[];
        final facultyData = {
          ...additionalData,
          'email': trimmedEmail,
          'password': trimmedPassword,
          'role': role,
          'createdAt': DateTime.now().toIso8601String(),
        };
        facultyList.add(jsonEncode(facultyData));
        await prefs.setStringList('faculty', facultyList);
      }
      
      // Continue with local storage mode
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('logged_in_role', role);
    await prefs.setString('logged_in_email', trimmedEmail);
    return true;
  }

  Future<bool> signIn({
    required String email,
    required String password,
    required String role,
  }) async {
    final trimmedEmail = email.trim();
    final trimmedPassword = password.trim();

    if (trimmedEmail.isEmpty || trimmedPassword.isEmpty) {
      return false;
    }

    if (role == 'student') {
      try {
        final queryByEmail = await FirebaseFirestore.instance
            .collection('students')
            .where('email', isEqualTo: trimmedEmail)
            .limit(1)
            .get();

        final queryByRegNo = await FirebaseFirestore.instance
            .collection('students')
            .where('regNo', isEqualTo: trimmedEmail)
            .limit(1)
            .get();

        final studentDocs = <Map<String, dynamic>>[];
        if (queryByEmail.docs.isNotEmpty) {
          studentDocs.add(queryByEmail.docs.first.data());
        }
        if (queryByRegNo.docs.isNotEmpty) {
          studentDocs.add(queryByRegNo.docs.first.data());
        }

        final prefs = await SharedPreferences.getInstance();
        final localStudents = prefs.getStringList('students') ?? <String>[];
        for (final entry in localStudents) {
          final student = jsonDecode(entry) as Map<String, dynamic>;
          studentDocs.add(student);
        }

        final matchingStudent = studentDocs.firstWhere(
          (student) => matchesStudentCredentials(
            student: student,
            identifier: trimmedEmail,
            password: trimmedPassword,
          ),
          orElse: () => <String, dynamic>{},
        );

        if (matchingStudent.isEmpty) {
          return false;
        }

        await prefs.setString('logged_in_role', role);
        await prefs.setString('logged_in_email', trimmedEmail);
        await prefs.setString('student_login_password', trimmedPassword);
        return true;
      } catch (_) {
        return false;
      }
    }

    if (role == 'faculty') {
      // Check local storage for faculty accounts
      try {
        final prefs = await SharedPreferences.getInstance();
        final facultyList = prefs.getStringList('faculty') ?? <String>[];
        
        for (final entry in facultyList) {
          final faculty = jsonDecode(entry) as Map<String, dynamic>;
          if (faculty['email']?.toString().trim() == trimmedEmail &&
              faculty['password']?.toString().trim() == trimmedPassword) {
            await prefs.setString('logged_in_role', role);
            await prefs.setString('logged_in_email', trimmedEmail);
            return true;
          }
        }
      } catch (_) {
        // Continue to Firebase
      }
    }

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: trimmedEmail,
        password: trimmedPassword,
      );
    } catch (_) {
      return false;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('logged_in_role', role);
    await prefs.setString('logged_in_email', trimmedEmail);
    return true;
  }

  Future<void> signOut() async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {
      // Ignore Firebase sign-out issues in local/demo mode.
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('logged_in_role');
    await prefs.remove('logged_in_email');
  }

  Future<String?> getLoggedInRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('logged_in_role');
  }

  Future<String?> getLoggedInEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('logged_in_email');
  }
}
