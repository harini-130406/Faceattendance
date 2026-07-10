import 'dart:io';
import 'dart:ui' as ui;

class PhotoQualityResult {
  const PhotoQualityResult({
    required this.isAcceptable,
    required this.brightness,
    required this.fileSizeBytes,
    required this.message,
  });

  final bool isAcceptable;
  final double brightness;
  final int fileSizeBytes;
  final String message;
}

class PhotoQualityService {
  PhotoQualityResult evaluateQuality({
    required int fileSizeBytes,
    required double brightness,
  }) {
    // Accept any image as long as it has a reasonable file size
    // Removed lighting constraints to work in any lighting condition
    final isAcceptable = fileSizeBytes > 10 * 1024;

    return PhotoQualityResult(
      isAcceptable: isAcceptable,
      brightness: brightness,
      fileSizeBytes: fileSizeBytes,
      message: isAcceptable
          ? 'Photo captured successfully!'
          : 'Image file is too small. Please try again.',
    );
  }

  Future<PhotoQualityResult> evaluateImageFile(File file) async {
    try {
      final brightness = await _getImageBrightness(file);
      final fileSizeBytes = await file.length();
      return evaluateQuality(
        fileSizeBytes: fileSizeBytes,
        brightness: brightness,
      );
    } catch (_) {
      final fileSizeBytes = await file.length();
      return PhotoQualityResult(
        isAcceptable: fileSizeBytes > 10 * 1024,
        brightness: 0,
        fileSizeBytes: fileSizeBytes,
        message: 'Photo captured. You can continue if the face is visible.',
      );
    }
  }

  Future<double> _getImageBrightness(File file) async {
    try {
      final data = await file.readAsBytes();
      final codec = await ui.instantiateImageCodec(data);
      final frame = await codec.getNextFrame();
      final byteData = await frame.image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );

      if (byteData == null) {
        return 100; // Return a default acceptable brightness
      }

      final pixels = byteData.buffer.asUint8List();
      double brightness = 0;
      for (int i = 0; i < pixels.length; i += 64) {
        final red = pixels[i];
        final green = pixels[i + 1];
        final blue = pixels[i + 2];
        brightness += 0.299 * red + 0.587 * green + 0.114 * blue;
      }

      final pixelCount = pixels.length ~/ 64;
      return pixelCount > 0 ? brightness / pixelCount : 100;
    } catch (e) {
      // Return a default acceptable brightness if processing fails
      return 100;
    }
  }
}
