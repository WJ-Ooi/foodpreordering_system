import 'package:flutter/material.dart';
import '../database_helper.dart';
import '../models/user.dart';
import 'login_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _securityQuestionController = TextEditingController();
  final _securityAnswerController = TextEditingController();
  final _adminCodeController = TextEditingController();

  String category = 'Customer';
  final categories = ['Customer', 'Vendor', 'Admin'];
  final String adminSecretCode = "SUPERADMIN2025";

  // Inline error messages
  String nameError = '';
  String emailError = '';
  String passwordError = '';
  String phoneError = '';
  String addressError = '';
  String questionError = '';
  String answerError = '';
  String adminCodeError = '';

  bool _validateEmail(String email) {
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return regex.hasMatch(email);
  }

  bool _validatePassword(String password) {
    final regex = RegExp(r'^\d{6,}$'); // at least 6 digits
    return regex.hasMatch(password);
  }

  void signup() async {
    setState(() {
      nameError = '';
      emailError = '';
      passwordError = '';
      phoneError = '';
      addressError = '';
      questionError = '';
      answerError = '';
      adminCodeError = '';
    });

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final phone = _phoneController.text.trim();
    final address = _addressController.text.trim();
    final question = _securityQuestionController.text.trim();
    final answer = _securityAnswerController.text.trim();
    final adminCode = _adminCodeController.text.trim();

    bool hasError = false;

    if (name.isEmpty) {
      nameError = 'Enter your name';
      hasError = true;
    }
    if (email.isEmpty) {
      emailError = 'Enter email';
      hasError = true;
    } else if (!_validateEmail(email)) {
      emailError = 'Invalid email';
      hasError = true;
    }

    if (password.isEmpty) {
      passwordError = 'Enter password';
      hasError = true;
    } else if (!_validatePassword(password)) {
      passwordError = 'Password must be 6 digits';
      hasError = true;
    }

    if (phone.isEmpty) {
      phoneError = 'Enter phone number';
      hasError = true;
    }
    if (address.isEmpty) {
      addressError = 'Enter address';
      hasError = true;
    }
    if (question.isEmpty) {
      questionError = 'Enter security question';
      hasError = true;
    }
    if (answer.isEmpty) {
      answerError = 'Enter security answer';
      hasError = true;
    }

    if (category == 'Admin' && adminCode != adminSecretCode) {
      adminCodeError = 'Invalid Admin Code';
      hasError = true;
    }

    if (hasError) {
      setState(() {});
      return;
    }

    final db = DatabaseHelper();
    final existingUser = await db.getUserByEmail(email);
    if (existingUser != null) {
      setState(() {
        emailError = 'Email already registered';
      });
      return;
    }

    final newUser = User(
      id: null, // SQLite AUTOINCREMENT
      name: name,
      email: email,
      password: password,
      category: category,
      phone: phone,
      address: address,
      securityQuestion: question,
      securityAnswer: answer,
    );

    await db.insertUser(newUser);
    await db.insertUser(newUser);

    // ✅ Show confirmation message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Signup successful! You can now login.'),
        duration: Duration(seconds: 2),
      ),
    );

    // Delay a bit before navigating to login
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    });

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign Up')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Icon(Icons.person_add, size: 60, color: Colors.orange),
            const SizedBox(height: 10),
            const Text(
              'Create New Account',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Name',
                prefixIcon: const Icon(Icons.person),
                errorText: nameError.isEmpty ? null : nameError,
              ),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'Email',
                prefixIcon: const Icon(Icons.email),
                errorText: emailError.isEmpty ? null : emailError,
              ),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: _passwordController,
              decoration: InputDecoration(
                labelText: 'Password (6 digits)',
                prefixIcon: const Icon(Icons.lock),
                errorText: passwordError.isEmpty ? null : passwordError,
              ),
              obscureText: true,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),

            TextField(
              controller: _phoneController,
              decoration: InputDecoration(
                labelText: 'Phone',
                prefixIcon: const Icon(Icons.phone),
                errorText: phoneError.isEmpty ? null : phoneError,
              ),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: _addressController,
              decoration: InputDecoration(
                labelText: 'Address',
                prefixIcon: const Icon(Icons.home),
                errorText: addressError.isEmpty ? null : addressError,
              ),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: _securityQuestionController,
              decoration: InputDecoration(
                labelText: 'Security Question',
                prefixIcon: const Icon(Icons.help),
                errorText: questionError.isEmpty ? null : questionError,
              ),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: _securityAnswerController,
              decoration: InputDecoration(
                labelText: 'Answer',
                prefixIcon: const Icon(Icons.verified_user),
                errorText: answerError.isEmpty ? null : answerError,
              ),
            ),
            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              value: category,
              items: categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => category = v!),
              decoration: const InputDecoration(
                labelText: 'Category',
                prefixIcon: Icon(Icons.category),
              ),
            ),
            const SizedBox(height: 10),

            if (category == 'Admin')
              TextField(
                controller: _adminCodeController,
                decoration: InputDecoration(
                  labelText: 'Admin Code',
                  prefixIcon: const Icon(Icons.lock_outline),
                  errorText: adminCodeError.isEmpty ? null : adminCodeError,
                ),
                obscureText: true,
              ),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: signup,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
              child: const Text('Sign Up'),
            ),
          ],
        ),
      ),
    );
  }
}
