import 'package:flutter/material.dart';
import '../models/user.dart';
import '../database_helper.dart';

class AdminAddUpdateUserScreen extends StatefulWidget {
  final User? user; // if null => add, else => update

  const AdminAddUpdateUserScreen({super.key, this.user});

  @override
  State<AdminAddUpdateUserScreen> createState() => _AdminAddUpdateUserScreenState();
}

class _AdminAddUpdateUserScreenState extends State<AdminAddUpdateUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _securityQuestionController = TextEditingController();
  final _securityAnswerController = TextEditingController();
  String category = 'Customer';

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

  void saveUser() async {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final phone = _phoneController.text.trim();
    final address = _addressController.text.trim();
    final securityQuestion = _securityQuestionController.text.trim();
    final securityAnswer = _securityAnswerController.text.trim();

    final db = DatabaseHelper();

    // Check duplicate email
    final existing = await db.getUserByEmail(email);
    if (widget.user != null) {
      // Update existing user
      if (existing != null && existing.id != widget.user!.id) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email already in use')));
        return;
      }

      final updatedUser = widget.user!
        ..name = name
        ..email = email
        ..password = password
        ..phone = phone
        ..address = address
        ..category = category
        ..securityQuestion = securityQuestion
        ..securityAnswer = securityAnswer;

      await db.updateUser(updatedUser);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('User updated successfully')));
    } else {
      // Add new user
      if (existing != null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email already in use')));
        return;
      }

      final newUser = User(
        id: null,
        name: name,
        email: email,
        password: password,
        phone: phone,
        address: address,
        category: category,
        securityQuestion: securityQuestion,
        securityAnswer: securityAnswer,
      );

      await db.insertUser(newUser);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('User added successfully')));
    }

    // small delay to allow user to see message, then pop and signal refresh
    await Future.delayed(const Duration(milliseconds: 600));
    Navigator.pop(context, true); // return true to refresh user list
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.user != null ? 'Update User' : 'Add User')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (v) => v!.isEmpty ? 'Name required' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Email required';
                  final regex = RegExp(r'^[\w\-.]+@([\w-]+\.)+[\w-]{2,4}\$');
                  if (!regex.hasMatch(v.trim())) return 'Enter a valid email';
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Password required';
                  if (v.length < 6) return 'Password must be at least 6 characters';
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'Phone'),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(labelText: 'Address'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: ['Customer', 'Vendor', 'Admin'].map((c) {
                  return DropdownMenuItem(value: c, child: Text(c));
                }).toList(),
                onChanged: (val) => setState(() => category = val!),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _securityQuestionController,
                decoration: const InputDecoration(labelText: 'Security Question'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _securityAnswerController,
                decoration: const InputDecoration(labelText: 'Security Answer'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: saveUser, child: const Text('Save')),
            ],
          ),
        ),
      ),
    );
  }
}
