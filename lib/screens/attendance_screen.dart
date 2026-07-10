import 'dart:io';

import 'package:camera/camera.dart';
import 'package:face_attendance_app/services/face_match_service.dart';
import 'package:face_attendance_app/services/firestore_service.dart';
import 'package:flutter/material.dart';
import 'camera_capture_screen.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final _firestoreService = FirestoreService();
  final _faceMatchService = FaceMatchService();
  bool _cameraReady = false;
  bool _attendanceMarked = false;
  bool _isCapturing = false;
  bool _isMatching = false;
  File? _capturedImageFile;
  String? _matchedStudentName;
  String _statusMessage = 'Start the camera flow to begin attendance marking.';

  Future<void> _startCameraFlow() async {
    setState(() {
      _isCapturing = true;
      _attendanceMarked = false;
      _statusMessage = 'Checking photo quality...';
    });

    final imagePath = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => const CameraCaptureScreen(
          title: 'Capture Attendance Photo',
          lensDirection: CameraLensDirection.front,
        ),
      ),
    );
    if (!mounted) return;

    if (imagePath == null) {
      setState(() {
        _isCapturing = false;
        _statusMessage = 'No image captured';
      });
      return;
    }

    setState(() {
      _isMatching = true;
    });

    final students = await _firestoreService.loadStudents();
    final match = await _faceMatchService.findBestMatch(
      capturedFile: File(imagePath),
      students: students,
    );

    if (!mounted) return;

    setState(() {
      _cameraReady = match.matched;
      _capturedImageFile = File(imagePath);
      _isCapturing = false;
      _isMatching = false;
      _statusMessage = match.message;
      _matchedStudentName = match.matchedStudentName;
    });

    if (match.matched) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Matched ${match.matchedStudentName ?? 'student'} photo.',
          ),
        ),
      );
    }
  }

  Future<void> _markAttendance() async {
    if (_capturedImageFile == null || !_cameraReady) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Capture a matching photo first.')),
      );
      return;
    }

    // Find the matched student's full details
    final students = await _firestoreService.loadStudents();
    Map<String, dynamic>? matchedStudent;
    for (final student in students) {
      if (student['name'] == _matchedStudentName) {
        matchedStudent = student;
        break;
      }
    }

    await _firestoreService.saveAttendance({
      'date': DateTime.now().toIso8601String(),
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'status': 'present',
      'imagePath': _capturedImageFile!.path,
      'matchedStudentName': _matchedStudentName,
      'studentId': matchedStudent?['studentId'] ?? '',
      'regNo': matchedStudent?['regNo'] ?? '',
      'department': matchedStudent?['department'] ?? '',
      'section': matchedStudent?['section'] ?? '',
      'email': matchedStudent?['email'] ?? '',
    });
    setState(() {
      _attendanceMarked = true;
      _statusMessage = 'Attendance recorded successfully for $_matchedStudentName.';
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Attendance recorded for $_matchedStudentName.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Take Attendance')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _cameraReady ? Icons.camera_alt : Icons.camera,
                size: 90,
                color: _cameraReady ? Colors.green : Colors.blue,
              ),
              const SizedBox(height: 16),
              Text(
                _statusMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isCapturing || _isMatching
                    ? null
                    : _startCameraFlow,
                child: Text(
                  _isCapturing || _isMatching
                      ? 'Checking photo...'
                      : 'Capture Attendance Photo',
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _cameraReady && !_isCapturing && !_isMatching
                    ? _markAttendance
                    : null,
                child: const Text('Mark Attendance'),
              ),
              const SizedBox(height: 12),
              if (_capturedImageFile != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    _capturedImageFile!,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              const SizedBox(height: 12),
              Text(
                _attendanceMarked
                    ? 'Attendance marked'
                    : _matchedStudentName == null
                    ? 'Waiting for capture'
                    : 'Matched: $_matchedStudentName',
                style: TextStyle(
                  color: _attendanceMarked ? Colors.green : Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
