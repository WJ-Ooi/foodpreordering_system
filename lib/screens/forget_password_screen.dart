import 'package:flutter/material.dart';
import '../database_helper.dart';
import '../models/user.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  State<ForgetPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgetPasswordScreen> {
  final _emailController = TextEditingController();
  final _securityAnswerController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  User? _user;

  Future<void> verifyEmail() async {
    final db = DatabaseHelper();
    _user = await db.getUserByEmail(_emailController.text.trim());

    if (_user == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Email not found')));
    } else {
      setState(() {}); // Show security question
    }
  }

  Future<void> resetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    final answer = _securityAnswerController.text.trim();
    final newPassword = _newPasswordController.text.trim();

    if (_user!.securityAnswer.toLowerCase() != answer.toLowerCase()) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Wrong answer')));
      return;
    }

    // Enforce minimum 6-character password
    if (newPassword.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password must be at least 6 characters')));
      return;
    }

    _user!.password = newPassword;
    final db = DatabaseHelper();
    await db.updateUser(_user!);

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Password updated successfully')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Forgot Password')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _user == null
            ? Column(
                children: [
                  TextField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Enter your email'),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(onPressed: verifyEmail, child: const Text('Verify')),
                ],
              )
            : Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Security Question: ${_user!.securityQuestion}'),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _securityAnswerController,
                      decoration: const InputDecoration(labelText: 'Your Answer'),
                      validator: (v) => v!.isEmpty ? 'Answer required' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _newPasswordController,
                      decoration: const InputDecoration(labelText: 'New Password'),
                      obscureText: true,
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Password required';
                        if (v.length < 6) return 'Password must be at least 6 characters';
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(onPressed: resetPassword, child: const Text('Reset Password')),
                  ],
                ),
              ),
      ),
    );
  }
}
