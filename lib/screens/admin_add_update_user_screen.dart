import 'package:flutter/material.dart';
import '../dummy_data.dart';
import '../models/user.dart';

class AdminAddUpdateUserScreen extends StatefulWidget {
  final User? user;
  const AdminAddUpdateUserScreen({super.key, this.user});

  @override
  State<AdminAddUpdateUserScreen> createState() => _AdminAddUpdateUserScreenState();
}

class _AdminAddUpdateUserScreenState extends State<AdminAddUpdateUserScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _securityQuestionController = TextEditingController();
  final _securityAnswerController = TextEditingController();
  String category = 'Customer';

  final categories = ['Customer', 'Vendor', 'Admin'];

  @override
  void initState() {
    super.initState();
    if (widget.user != null) {
      _nameController.text = widget.user!.name;
      _emailController.text = widget.user!.email;
      _passwordController.text = widget.user!.password;
      _phoneController.text = widget.user!.phone;
      _addressController.text = widget.user!.address;
      _securityQuestionController.text = widget.user!.securityQuestion;
      _securityAnswerController.text = widget.user!.securityAnswer;
      category = widget.user!.category;
    }
  }

  void saveUser() {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final phone = _phoneController.text.trim();
    final address = _addressController.text.trim();
    final question = _securityQuestionController.text.trim();
    final answer = _securityAnswerController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty || phone.isEmpty || address.isEmpty || question.isEmpty || answer.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }

    if (widget.user != null) {
      // Update user
      setState(() {
        widget.user!
          ..name = name
          ..email = email
          ..password = password
          ..phone = phone
          ..address = address
          ..securityQuestion = question
          ..securityAnswer = answer
          ..category = category;
      });
    } else {
      // Add new user
      final newUser = User(
        id: DummyData.users.isEmpty ? 1 : DummyData.users.last.id + 1,
        name: name,
        email: email,
        password: password,
        phone: phone,
        address: address,
        securityQuestion: question,
        securityAnswer: answer,
        category: category,
      );
      DummyData.users.add(newUser);
    }

    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('User saved successfully')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.user != null ? 'Update User' : 'Add User')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Name')),
            const SizedBox(height: 10),
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email')),
            const SizedBox(height: 10),
            TextField(controller: _passwordController, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
            const SizedBox(height: 10),
            TextField(controller: _phoneController, decoration: const InputDecoration(labelText: 'Phone')),
            const SizedBox(height: 10),
            TextField(controller: _addressController, decoration: const InputDecoration(labelText: 'Address')),
            const SizedBox(height: 10),
            TextField(controller: _securityQuestionController, decoration: const InputDecoration(labelText: 'Security Question')),
            const SizedBox(height: 10),
            TextField(controller: _securityAnswerController, decoration: const InputDecoration(labelText: 'Answer')),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: category,
              items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => category = v!),
              decoration: const InputDecoration(labelText: 'Category'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: saveUser,
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              child: const Text('Save User'),
            ),
          ],
        ),
      ),
    );
  }
}
