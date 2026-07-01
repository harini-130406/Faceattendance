import 'package:face_attendance_app/services/auth_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthService student credential matching', () {
    test('matches email and register number with stored password', () {
      final student = {
        'email': 'student@example.com',
        'regNo': 'REG1001',
        'password': 'secret123',
      };

      expect(
        AuthService.matchesStudentCredentials(
          student: student,
          identifier: 'student@example.com',
          password: 'secret123',
        ),
        isTrue,
      );

      expect(
        AuthService.matchesStudentCredentials(
          student: student,
          identifier: 'REG1001',
          password: 'secret123',
        ),
        isTrue,
      );

      expect(
        AuthService.matchesStudentCredentials(
          student: student,
          identifier: 'REG1001',
          password: 'wrong-password',
        ),
        isFalse,
      );
    });
  });
}
