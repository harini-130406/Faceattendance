import 'dart:convert';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:face_attendance_app/services/firestore_service.dart';
import 'package:face_attendance_app/services/photo_quality_service.dart';
import 'package:flutter/material.dart';

import 'camera_capture_screen.dart';

class StudentProfileScreen extends StatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  final _firestoreService = FirestoreService();
  final _photoQualityService = PhotoQualityService();
  final _nameController = TextEditingController();
  final _regNoController = TextEditingController();
  final _departmentController = TextEditingController();
  final _sectionController = TextEditingController();

  Map<String, dynamic>? _student;
  bool _isLoading = true;
  bool _isSaving = false;
  File? _previewFile;
  String? _previewBase64;
  String _statusMessage =
      'Load your profile to edit details or recapture the photo.';

  @override
  void initState() {
    super.initState();
    _loadStudent();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _regNoController.dispose();
    _departmentController.dispose();
    _sectionController.dispose();
    super.dispose();
  }

  Future<void> _loadStudent() async {
    setState(() {
      _isLoading = true;
    });

    final student = await _firestoreService.loadCurrentStudent();
    if (!mounted) return;

    setState(() {
      _student = student;
      _nameController.text = student?['name']?.toString() ?? '';
      _regNoController.text = student?['regNo']?.toString() ?? '';
      _departmentController.text = student?['department']?.toString() ?? '';
      _sectionController.text = student?['section']?.toString() ?? '';
      _previewBase64 = student?['imageBase64']?.toString();
      _previewFile = null;
      _isLoading = false;
      _statusMessage = student == null
          ? 'No student profile found. Register first.'
          : 'Profile loaded. You can edit and save changes.';
    });
  }

  Future<void> _retakePhoto() async {
    setState(() {
      _statusMessage = 'Opening camera...';
    });

    final imagePath = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => const CameraCaptureScreen(
          title: 'Recapture Student Photo',
          lensDirection: CameraLensDirection.front,
        ),
      ),
    );

    if (imagePath == null) {
      if (!mounted) return;
      setState(() {
        _statusMessage = 'No new photo captured.';
      });
      return;
    }

    final file = File(imagePath);
    final quality = await _photoQualityService.evaluateImageFile(file);
    final bytes = await file.readAsBytes();

    if (!mounted) return;
    setState(() {
      _previewFile = file;
      _previewBase64 = base64Encode(bytes);
      _statusMessage = quality.message;
    });
  }

  Future<void> _saveProfile() async {
    if (_nameController.text.trim().isEmpty ||
        _regNoController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name and register number are required.')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final studentData = {
      'studentId': _regNoController.text.trim(),
      'name': _nameController.text.trim(),
      'regNo': _regNoController.text.trim(),
      'email': _student?['email']?.toString() ?? '',
      'department': _departmentController.text.trim(),
      'section': _sectionController.text.trim(),
      'imageBase64': _previewBase64 ?? _student?['imageBase64'],
      'imagePath': _previewFile?.path ?? _student?['imagePath'],
    };

    await _firestoreService.saveStudent(studentData);
    if (!mounted) return;

    setState(() {
      _isSaving = false;
      _student = studentData;
      _statusMessage = 'Profile saved successfully.';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile saved successfully.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final imageBase64 = _previewBase64 ?? _student?['imageBase64']?.toString();
    final imageBytes = imageBase64 == null || imageBase64.isEmpty
        ? null
        : base64Decode(imageBase64);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Profile'),
        actions: [
          IconButton(onPressed: _loadStudent, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (imageBytes != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Image.memory(
                      imageBytes,
                      height: 260,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  )
                else
                  Container(
                    height: 260,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Text('No profile photo saved yet'),
                  ),
                const SizedBox(height: 16),
                Text(
                  _statusMessage,
                  style: TextStyle(color: Colors.grey.shade700),
                ),
                const SizedBox(height: 16),
                _EditableField(controller: _nameController, label: 'Name'),
                _EditableField(
                  controller: _regNoController,
                  label: 'Register Number',
                ),
                _EditableField(
                  controller: _departmentController,
                  label: 'Department',
                ),
                _EditableField(
                  controller: _sectionController,
                  label: 'Section',
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _retakePhoto,
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('Retake Photo'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isSaving ? null : _saveProfile,
                        icon: const Icon(Icons.save),
                        label: Text(_isSaving ? 'Saving...' : 'Save Profile'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _EditableField extends StatelessWidget {
  const _EditableField({required this.controller, required this.label});

  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}
