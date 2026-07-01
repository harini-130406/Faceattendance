import 'package:face_attendance_app/services/auth_service.dart';
import 'package:face_attendance_app/services/firestore_service.dart';
import 'package:face_attendance_app/services/password_reset_service.dart';
import 'package:flutter/material.dart';
import 'register_student_screen.dart';

class StudentLoginScreen extends StatefulWidget {
  const StudentLoginScreen({super.key, this.onLoginSuccess});

  final VoidCallback? onLoginSuccess;

  @override
  State<StudentLoginScreen> createState() => _StudentLoginScreenState();
}

class _StudentLoginScreenState extends State<StudentLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  final _passwordResetService = PasswordResetService();
  final _firestoreService = FirestoreService();
  bool _obscurePassword = true;
  bool _isSubmitting = false;
  bool _hasSavedProfile = false;
  String _savedStudentName = '';

  @override
  void initState() {
    super.initState();
    _loadSavedProfile();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedProfile() async {
    final students = await _firestoreService.loadStudents();
    if (!mounted) return;
    if (students.isNotEmpty) {
      final savedStudent = students.last;
      setState(() {
        _hasSavedProfile = true;
        _savedStudentName = (savedStudent['name'] ?? '').toString();
        _emailController.text =
            (savedStudent['email'] ?? savedStudent['regNo'] ?? '').toString();
      });
    }
  }

  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSubmitting = true);
      final success = await _authService.signIn(
        email: _emailController.text,
        password: _passwordController.text,
        role: 'student',
      );
      if (!mounted) return;
      if (success) {
        widget.onLoginSuccess?.call();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Login failed. Please try again.')),
        );
      }
      setState(() => _isSubmitting = false);
    }
  }

  Future<void> _forgotPassword() async {
    final email = _emailController.text.trim();
    final success = await _passwordResetService.sendResetEmail(
      email.isNotEmpty ? email : null,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Password reset email sent. Please check your inbox.'
              : 'Password reset could not be sent. Please use the registered email address or contact support.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Student Login')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.school, size: 90, color: Colors.green),
                const SizedBox(height: 20),
                const Text(
                  'Student Portal',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  _hasSavedProfile
                      ? 'Welcome back, $_savedStudentName'
                      : 'Register and manage your student profile',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 30),
                TextFormField(
                  controller: _emailController,
                  validator: (value) => value == null || value.isEmpty
                      ? 'Enter your email or register number'
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Email or Register Number',
                    prefixIcon: Icon(Icons.email),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  validator: (value) => value == null || value.isEmpty
                      ? 'Enter your password'
                      : null,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _handleLogin,
                    child: Text(
                      _isSubmitting
                          ? 'Signing in...'
                          : (_hasSavedProfile
                                ? 'Continue to Dashboard'
                                : 'Login as Student'),
                      style: const TextStyle(fontSize: 18),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: _forgotPassword,
                  child: const Text('Forgot Password?'),
                ),
                if (!_hasSavedProfile)
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RegisterStudentScreen(),
                        ),
                      );
                    },
                    child: const Text('New User? Register'),
                  )
                else
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RegisterStudentScreen(),
                        ),
                      );
                    },
                    child: const Text('Update Profile'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
