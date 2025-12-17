import 'package:flutter/material.dart';
import '../dummy_data.dart';
import '../models/user.dart';
import 'login_screen.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  final _emailController = TextEditingController();
  final _answerController = TextEditingController();
  final _passwordController = TextEditingController();

  User? _user;
  bool _emailVerified = false;
  bool _answerVerified = false;

  void verifyEmail() {
    final email = _emailController.text.trim();
    final user = DummyData.users.firstWhere(
      (u) => u.email == email,
      orElse: () => User(
        id: -1,
        name: '',
        email: '',
        password: '',
        category: '',
        phone: '',
        address: '',
        securityQuestion: '',
        securityAnswer: '',
      ),
    );

    if (user.id != -1) {
      setState(() {
        _user = user;
        _emailVerified = true;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email not found')));
    }
  }

  void verifyAnswer() {
    final answer = _answerController.text.trim();
    if (_user != null && answer.toLowerCase() == _user!.securityAnswer.toLowerCase()) {
      setState(() {
        _answerVerified = true;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Incorrect answer')));
    }
  }

  void resetPassword() {
    final newPassword = _passwordController.text.trim();
    if (newPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter new password')));
      return;
    }

    if (_user != null) {
      _user!.password = newPassword; // password field is mutable
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password reset successfully')));
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Forget Password')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Icon(Icons.lock_reset, size: 60, color: Colors.orange),
            const SizedBox(height: 10),
            const Text('Reset Your Password', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            // Step 1: Email verification
            if (!_emailVerified)
              Column(
                children: [
                  TextField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Enter your registered email', prefixIcon: Icon(Icons.email)),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(onPressed: verifyEmail, child: const Text('Verify Email')),
                ],
              ),

            // Step 2: Security question
            if (_emailVerified && !_answerVerified)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Security Question:', style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(_user!.securityQuestion),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _answerController,
                    decoration: const InputDecoration(labelText: 'Your Answer', prefixIcon: Icon(Icons.verified_user)),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(onPressed: verifyAnswer, child: const Text('Verify Answer')),
                ],
              ),

            // Step 3: Reset password
            if (_answerVerified)
              Column(
                children: [
                  TextField(
                    controller: _passwordController,
                    decoration: const InputDecoration(labelText: 'New Password', prefixIcon: Icon(Icons.lock)),
                    obscureText: true,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(onPressed: resetPassword, child: const Text('Reset Password')),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
