import 'package:firebase_auth/firebase_auth.dart';

class PasswordResetService {
  static const String supportEmail = 'proconnect795@gmail.com';

  Future<bool> sendResetEmail([String? email]) async {
    final targetEmail = (email ?? supportEmail).trim();
    if (targetEmail.isEmpty) {
      return false;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: targetEmail);
      return true;
    } catch (_) {
      return false;
    }
  }
}
