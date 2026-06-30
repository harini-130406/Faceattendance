import 'dart:io';
import 'package:face_attendance_app/services/photo_quality_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class AttendanceCaptureResult {
  const AttendanceCaptureResult({
    required this.file,
    required this.message,
    required this.accepted,
  });

  final File? file;
  final String message;
  final bool accepted;
}

class AttendanceService {
  final PhotoQualityService _photoQualityService = PhotoQualityService();

  Future<AttendanceCaptureResult> captureAttendancePhoto() async {
    final cameraStatus = await Permission.camera.request();
    if (!cameraStatus.isGranted) {
      return const AttendanceCaptureResult(
        file: null,
        message: 'Camera permission is required.',
        accepted: false,
      );
    }

    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.rear,
      imageQuality: 90,
    );

    if (pickedFile == null) {
      return const AttendanceCaptureResult(
        file: null,
        message: 'No photo was captured.',
        accepted: false,
      );
    }

    final file = File(pickedFile.path);
    final quality = await _photoQualityService.evaluateImageFile(file);

    return AttendanceCaptureResult(
      file: file,
      message: quality.message,
      accepted: quality.isAcceptable,
    );
  }
}
