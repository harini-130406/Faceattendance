import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

class FaceMatchResult {
  const FaceMatchResult({
    required this.matched,
    required this.score,
    required this.message,
    this.matchedStudentName,
  });

  final bool matched;
  final double score;
  final String message;
  final String? matchedStudentName;
}

class FaceMatchService {
  static const double _matchThreshold = 0.78;

  Future<FaceMatchResult> findBestMatch({
    required File capturedFile,
    required List<Map<String, dynamic>> students,
  }) async {
    final capturedSignature = await _buildSignatureFromFile(capturedFile);
    double bestScore = 0;
    String? bestStudentName;

    for (final student in students) {
      final imageBase64 = student['imageBase64']?.toString();
      if (imageBase64 == null || imageBase64.isEmpty) {
        continue;
      }

      final referenceBytes = base64Decode(imageBase64);
      final referenceSignature = await _buildSignatureFromBytes(referenceBytes);
      final score = _compareSignatures(capturedSignature, referenceSignature);
      if (score > bestScore) {
        bestScore = score;
        bestStudentName = student['name']?.toString();
      }
    }

    final matched = bestScore >= _matchThreshold;
    return FaceMatchResult(
      matched: matched,
      score: bestScore,
      matchedStudentName: matched ? bestStudentName : null,
      message: matched
          ? 'Face matched with the registered student photo.'
          : 'Face did not match the stored student photo. Please try again.',
    );
  }

  Future<List<double>> _buildSignatureFromFile(File file) async {
    final bytes = await file.readAsBytes();
    return _buildSignatureFromBytes(bytes);
  }

  Future<List<double>> _buildSignatureFromBytes(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: 16,
      targetHeight: 16,
    );
    final frame = await codec.getNextFrame();
    final byteData = await frame.image.toByteData(
      format: ui.ImageByteFormat.rawRgba,
    );

    if (byteData == null) {
      return <double>[];
    }

    final pixels = byteData.buffer.asUint8List();
    final signature = <double>[];
    for (int i = 0; i < pixels.length; i += 4) {
      final red = pixels[i];
      final green = pixels[i + 1];
      final blue = pixels[i + 2];
      signature.add(0.299 * red + 0.587 * green + 0.114 * blue);
    }
    return signature;
  }

  double _compareSignatures(List<double> first, List<double> second) {
    if (first.isEmpty || second.isEmpty) {
      return 0;
    }

    final length = first.length < second.length ? first.length : second.length;
    double difference = 0;
    for (var index = 0; index < length; index++) {
      difference += (first[index] - second[index]).abs();
    }

    final averageDifference = difference / length;
    final normalizedScore = 1 - (averageDifference / 255);
    if (normalizedScore < 0) {
      return 0;
    }
    if (normalizedScore > 1) {
      return 1;
    }
    return normalizedScore;
  }
}import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

class FaceMatchResult {
  const FaceMatchResult({
    required this.matched,
    required this.score,
    required this.message,
    this.matchedStudentName,
  });

  final bool matched;
  final double score;
  final String message;
  final String? matchedStudentName;
}

class FaceMatchService {
  static const double _matchThreshold = 0.78;

  Future<FaceMatchResult> findBestMatch({
    required File capturedFile,
    required List<Map<String, dynamic>> students,
  }) async {
    final capturedSignature = await _buildSignatureFromFile(capturedFile);
    double bestScore = 0;
    String? bestStudentName;

    for (final student in students) {
      final imageBase64 = student['imageBase64']?.toString();
      if (imageBase64 == null || imageBase64.isEmpty) {
        continue;
      }

      final referenceBytes = base64Decode(imageBase64);
      final referenceSignature = await _buildSignatureFromBytes(referenceBytes);
      final score = _compareSignatures(capturedSignature, referenceSignature);
      if (score > bestScore) {
        bestScore = score;
        bestStudentName = student['name']?.toString();
      }
    }

    final matched = bestScore >= _matchThreshold;
    return FaceMatchResult(
      matched: matched,
      score: bestScore,
      matchedStudentName: matched ? bestStudentName : null,
      message: matched
          ? 'Face matched with the registered student photo.'
          : 'Face did not match the stored student photo. Please try again.',
    );
  }

  Future<List<double>> _buildSignatureFromFile(File file) async {
    final bytes = await file.readAsBytes();
    return _buildSignatureFromBytes(bytes);
  }

  Future<List<double>> _buildSignatureFromBytes(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: 16,
      targetHeight: 16,
    );
    final frame = await codec.getNextFrame();
    final byteData = await frame.image.toByteData(
      format: ui.ImageByteFormat.rawRgba,
    );

    if (byteData == null) {
      return <double>[];
    }

    final pixels = byteData.buffer.asUint8List();
    final signature = <double>[];
    for (int i = 0; i < pixels.length; i += 4) {
      final red = pixels[i];
      final green = pixels[i + 1];
      final blue = pixels[i + 2];
      signature.add(0.299 * red + 0.587 * green + 0.114 * blue);
    }
    return signature;
  }

  double _compareSignatures(List<double> first, List<double> second) {
    if (first.isEmpty || second.isEmpty) {
      return 0;
    }

    final length = first.length < second.length ? first.length : second.length;
    double difference = 0;
    for (var index = 0; index < length; index++) {
      difference += (first[index] - second[index]).abs();
    }

    final averageDifference = difference / length;
    final normalizedScore = 1 - (averageDifference / 255);
    if (normalizedScore < 0) {
      return 0;
    }
    if (normalizedScore > 1) {
      return 1;
    }
    return normalizedScore;
  }
}
