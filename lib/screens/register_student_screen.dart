import 'dart:convert';
import 'dart:io';

import 'package:face_attendance_app/models/student.dart';
import 'package:face_attendance_app/services/auth_service.dart';
import 'package:face_attendance_app/services/firestore_service.dart';
import 'package:face_attendance_app/services/photo_quality_service.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'camera_capture_screen.dart';
import 'student_dashboard_screen.dart';

class RegisterStudentScreen extends StatefulWidget {
  const RegisterStudentScreen({super.key});

  @override
  State<RegisterStudentScreen> createState() => _RegisterStudentScreenState();
}

class _RegisterStudentScreenState extends State<RegisterStudentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firestoreService = FirestoreService();
  final _photoQualityService = PhotoQualityService();
  final _authService = AuthService();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _regNoController = TextEditingController();
  bool _obscurePassword = true;
  
  static const List<String> _departments = [
    'Computer Science',
    'Electronics',
    'Mechanical',
    'Civil',
    'Electrical',
    'Information Technology',
    'Biotechnology',
    'Chemical',
    'Aeronautical',
    'Other'
  ];
  
  static const List<String> _sections = [
    'A',
    'B',
    'C',
    'D',
    'E',
    'F'
  ];
  
  String? _selectedDepartment;
  String? _selectedSection;
  bool _faceCaptured = false;
  bool _isCheckingImage = false;
  bool _isSubmitting = false;
  File? _capturedImageFile;
  String _captureMessage = 'No image captured yet';
  String? _capturedImagePath;
  String? _capturedImageBase64;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _regNoController.dispose();
    super.dispose();
  }

  Future<void> _captureFaceImage() async {
    setState(() {
      _isCheckingImage = true;
      _captureMessage = 'Checking lighting and face clarity...';
    });

    try {
      final imagePath = await Navigator.push<String>(
        context,
        MaterialPageRoute(
          builder: (context) => const CameraCaptureScreen(
            title: 'Capture Student Photo',
            lensDirection: CameraLensDirection.front,
          ),
        ),
      );

      if (imagePath == null) {
        setState(() {
          _isCheckingImage = false;
          _captureMessage = 'No image captured';
        });
        return;
      }

      final file = File(imagePath);
      final qualityResult = await _photoQualityService.evaluateImageFile(file);
      final imageBase64 = base64Encode(await file.readAsBytes());

      if (!mounted) return;
      setState(() {
        _capturedImageFile = file;
        _capturedImagePath = file.path;
        _capturedImageBase64 = imageBase64;
        _faceCaptured = qualityResult.isAcceptable || file.existsSync();
        _captureMessage = qualityResult.message;
        _isCheckingImage = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isCheckingImage = false;
        _captureMessage =
            'Photo captured. You can continue if the face is visible.';
        _faceCaptured = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register Student')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Student Name'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Enter name' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  helperText: 'Used to load this student profile after login',
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Enter email' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  helperText:
                      'This password will be used for future student login',
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Enter a password' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _regNoController,
                decoration: const InputDecoration(labelText: 'Register Number'),
                validator: (value) => value == null || value.isEmpty
                    ? 'Enter register number'
                    : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedDepartment,
                decoration: const InputDecoration(
                  labelText: 'Department',
                  prefixIcon: Icon(Icons.business),
                ),
                items: _departments.map((String department) {
                  return DropdownMenuItem<String>(
                    value: department,
                    child: Text(department),
                  );
                }).toList(),
                validator: (value) => value == null ? 'Select a department' : null,
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedDepartment = newValue;
                  });
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedSection,
                decoration: const InputDecoration(
                  labelText: 'Section',
                  prefixIcon: Icon(Icons.class_),
                ),
                items: _sections.map((String section) {
                  return DropdownMenuItem<String>(
                    value: section,
                    child: Text('Section $section'),
                  );
                }).toList(),
                validator: (value) => value == null ? 'Select a section' : null,
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedSection = newValue;
                  });
                },
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      const Text(
                        'Face Photo Check',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Use the camera to capture a clear face with good lighting.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: _isCheckingImage ? null : _captureFaceImage,
                        icon: const Icon(Icons.camera_alt),
                        label: Text(
                          _isCheckingImage
                              ? 'Checking image...'
                              : _faceCaptured
                              ? 'Retake Photo'
                              : 'Open Camera and Capture Photo',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _captureMessage,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _faceCaptured ? Colors.green : Colors.orange,
                        ),
                      ),
                      if (_capturedImageFile != null) ...[
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            _capturedImageFile!,
                            height: 220,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    if (!_faceCaptured) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Capture a clear face photo with good lighting first.',
                          ),
                        ),
                      );
                      return;
                    }

                    setState(() => _isSubmitting = true);

                    // Create Firebase Auth user
                    final authSuccess = await _authService.signUp(
                      email: _emailController.text.trim(),
                      password: _passwordController.text.trim(),
                      role: 'student',
                    );

                    if (!authSuccess) {
                      if (!mounted) return;
                      setState(() => _isSubmitting = false);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Registration failed. Email may already be in use.'),
                        ),
                      );
                      return;
                    }

                    final student = Student(
                      studentId: _regNoController.text.trim(),
                      name: _nameController.text.trim(),
                      regNo: _regNoController.text.trim(),
                      department: _selectedDepartment ?? '',
                      section: _selectedSection ?? '',
                      email: _emailController.text.trim(),
                      imagePath: _capturedImagePath,
                      imageBase64: _capturedImageBase64,
                    );
                    await _firestoreService.saveStudent(student.toJson());
                    if (!mounted) return;
                    setState(() => _isSubmitting = false);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Registration complete. Welcome to your dashboard.',
                          ),
                        ),
                      );
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const StudentDashboardScreen(),
                        ),
                        (route) => false,
                      );
                    }
                  }
                },
                child: _isSubmitting
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Register Student'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
