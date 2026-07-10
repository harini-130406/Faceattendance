import 'dart:convert';
import 'dart:io';
import 'dart:math';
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
  static const double _matchThreshold = 0.65; // Lowered threshold for better matching

  Future<FaceMatchResult> findBestMatch({
    required File capturedFile,
    required List<Map<String, dynamic>> students,
  }) async {
    final capturedSignature = await _buildSignatureFromFile(capturedFile);
    final capturedHistogram = await _buildHistogramFromFile(capturedFile);
    
    double bestScore = 0;
    String? bestStudentName;
    String? bestStudentId;
    String? bestStudentRegNo;

    for (final student in students) {
      final imageBase64 = student['imageBase64']?.toString();
      if (imageBase64 == null || imageBase64.isEmpty) {
        continue;
      }

      final referenceBytes = base64Decode(imageBase64);
      final referenceSignature = await _buildSignatureFromBytes(referenceBytes);
      final referenceHistogram = await _buildHistogramFromBytes(referenceBytes);
      
      // Combine multiple comparison methods for better accuracy
      final signatureScore = _compareSignatures(capturedSignature, referenceSignature);
      final histogramScore = _compareHistograms(capturedHistogram, referenceHistogram);
      
      // Weighted combination: signature (70%) + histogram (30%)
      final combinedScore = (signatureScore * 0.7) + (histogramScore * 0.3);
      
      if (combinedScore > bestScore) {
        bestScore = combinedScore;
        bestStudentName = student['name']?.toString();
        bestStudentId = student['studentId']?.toString();
        bestStudentRegNo = student['regNo']?.toString();
      }
    }

    final matched = bestScore >= _matchThreshold;
    return FaceMatchResult(
      matched: matched,
      score: bestScore,
      matchedStudentName: matched ? bestStudentName : null,
      message: matched
          ? 'Face matched: $bestStudentName ($bestStudentRegNo) - Score: ${(bestScore * 100).toStringAsFixed(1)}%'
          : 'No match found. Best score: ${(bestScore * 100).toStringAsFixed(1)}%. Please try again with better lighting.',
    );
  }

  Future<List<double>> _buildSignatureFromFile(File file) async {
    final bytes = await file.readAsBytes();
    return _buildSignatureFromBytes(bytes);
  }

  Future<Map<String, int>> _buildHistogramFromFile(File file) async {
    final bytes = await file.readAsBytes();
    return _buildHistogramFromBytes(bytes);
  }

  Future<Map<String, int>> _buildHistogramFromBytes(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: 32,
      targetHeight: 32,
    );
    final frame = await codec.getNextFrame();
    final byteData = await frame.image.toByteData(
      format: ui.ImageByteFormat.rawRgba,
    );

    if (byteData == null) {
      return {};
    }

    final pixels = byteData.buffer.asUint8List();
    final histogram = <String, int>{
      'r': 0,
      'g': 0,
      'b': 0,
    };

    for (int i = 0; i < pixels.length; i += 4) {
      final red = pixels[i];
      final green = pixels[i + 1];
      final blue = pixels[i + 2];
      histogram['r'] = (histogram['r'] ?? 0) + red;
      histogram['g'] = (histogram['g'] ?? 0) + green;
      histogram['b'] = (histogram['b'] ?? 0) + blue;
    }

    return histogram;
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

  double _compareHistograms(Map<String, int> first, Map<String, int> second) {
    if (first.isEmpty || second.isEmpty) {
      return 0;
    }

    final r1 = first['r'] ?? 0;
    final g1 = first['g'] ?? 0;
    final b1 = first['b'] ?? 0;
    
    final r2 = second['r'] ?? 0;
    final g2 = second['g'] ?? 0;
    final b2 = second['b'] ?? 0;
    
    final total1 = r1 + g1 + b1;
    final total2 = r2 + g2 + b2;
    
    if (total1 == 0 || total2 == 0) {
      return 0;
    }
    
    // Normalize histograms
    final r1Norm = r1 / total1;
    final g1Norm = g1 / total1;
    final b1Norm = b1 / total1;
    
    final r2Norm = r2 / total2;
    final g2Norm = g2 / total2;
    final b2Norm = b2 / total2;
    
    // Calculate similarity using cosine-like comparison
    final dotProduct = (r1Norm * r2Norm) + (g1Norm * g2Norm) + (b1Norm * b2Norm);
    final magnitude1 = (r1Norm * r1Norm) + (g1Norm * g1Norm) + (b1Norm * b1Norm);
    final magnitude2 = (r2Norm * r2Norm) + (g2Norm * g2Norm) + (b2Norm * b2Norm);
    
    if (magnitude1 == 0 || magnitude2 == 0) {
      return 0;
    }
    
    return dotProduct / (magnitude1 * magnitude2).sqrt();
  }
}
