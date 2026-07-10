import 'package:face_attendance_app/services/image_compare_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ImageComparisonService', () {
    test('returns a high similarity for matching color profiles', () {
      final service = ImageComparisonService();
      final left = [120, 140, 160, 180, 200];
      final right = [120, 140, 160, 180, 200];

      final similarity = service.calculateSimilarity(left, right);

      expect(similarity, greaterThan(95));
    });

    test('returns a low similarity for different profiles', () {
      final service = ImageComparisonService();
      final left = [10, 20, 30, 40, 50];
      final right = [200, 220, 240, 255, 255];

      final similarity = service.calculateSimilarity(left, right);

      expect(similarity, lessThan(20));
    });
  });
}
