import 'package:flutter/material.dart';
import '../dummy_data.dart';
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
  final _adminCodeController = TextEditingController(); // New field
  String category = 'Customer';

  final categories = ['Customer', 'Vendor', 'Admin'];
  final String adminSecretCode = "SUPERADMIN2025"; // Set your secret code here

  void signup() {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final phone = _phoneController.text.trim();
    final address = _addressController.text.trim();
    final question = _securityQuestionController.text.trim();
    final answer = _securityAnswerController.text.trim();
    final adminCode = _adminCodeController.text.trim();

    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        phone.isEmpty ||
        address.isEmpty ||
        question.isEmpty ||
        answer.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill all required fields')));
      return;
    }

    // Check if email is already registered
    final exists = DummyData.users.any((u) => u.email == email);
    if (exists) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Email already registered')));
      return;
    }

    // Validate admin code if category is Admin
    if (category == 'Admin' && adminCode != adminSecretCode) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid Admin Code')));
      return;
    }

    final newUser = User(
      id: DummyData.users.isEmpty ? 1 : DummyData.users.last.id + 1,
      name: name,
      email: email,
      password: password,
      category: category,
      phone: phone,
      address: address,
      securityQuestion: question,
      securityAnswer: answer,
    );

    DummyData.users.add(newUser);

    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account created successfully')));
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const LoginScreen()));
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
            const Text('Create New Account',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                    labelText: 'Name', prefixIcon: Icon(Icons.person))),
            const SizedBox(height: 10),
            TextField(
                controller: _emailController,
                decoration: const InputDecoration(
                    labelText: 'Email', prefixIcon: Icon(Icons.email))),
            const SizedBox(height: 10),
            TextField(
                controller: _passwordController,
                decoration: const InputDecoration(
                    labelText: 'Password', prefixIcon: Icon(Icons.lock)),
                obscureText: true),
            const SizedBox(height: 10),
            TextField(
                controller: _phoneController,
                decoration: const InputDecoration(
                    labelText: 'Phone', prefixIcon: Icon(Icons.phone))),
            const SizedBox(height: 10),
            TextField(
                controller: _addressController,
                decoration: const InputDecoration(
                    labelText: 'Address', prefixIcon: Icon(Icons.home))),
            const SizedBox(height: 10),
            TextField(
                controller: _securityQuestionController,
                decoration: const InputDecoration(
                    labelText: 'Security Question', prefixIcon: Icon(Icons.help))),
            const SizedBox(height: 10),
            TextField(
                controller: _securityAnswerController,
                decoration: const InputDecoration(
                    labelText: 'Answer', prefixIcon: Icon(Icons.verified_user))),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: category,
              items: categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => category = v!),
              decoration: const InputDecoration(
                  labelText: 'Category', prefixIcon: Icon(Icons.category)),
            ),
            const SizedBox(height: 10),
            // Only show Admin Code field if Admin is selected
            if (category == 'Admin')
              TextField(
                controller: _adminCodeController,
                decoration: const InputDecoration(
                    labelText: 'Admin Code', prefixIcon: Icon(Icons.lock_outline)),
                obscureText: true,
              ),
            const SizedBox(height: 20),
            ElevatedButton(
                onPressed: signup,
                style:
                    ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                child: const Text('Sign Up')),
          ],
        ),
      ),
    );
  }
}
