import 'dart:math' as math;

class ImageComparisonService {
  double calculateSimilarity(
    List<int> studentFeatures,
    List<int> classFeatures,
  ) {
    if (studentFeatures.isEmpty || classFeatures.isEmpty) {
      return 0;
    }

    final size = math.min(studentFeatures.length, classFeatures.length);
    double totalDifference = 0;

    for (var i = 0; i < size; i++) {
      final diff = (studentFeatures[i] - classFeatures[i]).abs();
      totalDifference += diff;
    }

    final averageDifference = totalDifference / size;
    final similarity = math.max(0, 100 - averageDifference);
    return similarity.clamp(0, 100).toDouble();
  }
}
