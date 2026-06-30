import 'package:firebase_auth/firebase_auth.dart';

class PasswordResetService {
  static const String supportEmail = 'proconnect795@gmail.com';

  Future<bool> sendResetEmail([String email = supportEmail]) async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      return true;
    } catch (_) {
      return false;
    }
  }
}
