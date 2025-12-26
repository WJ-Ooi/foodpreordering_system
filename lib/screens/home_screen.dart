import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/user.dart';
import '../screens/menu_screen.dart';
import '../screens/cart_screen.dart';
import '../screens/order_screen.dart';
import '../screens/feedback_screen.dart';
import '../screens/feedback_view_screen.dart';
import '../screens/admin_user_screen.dart';
import '../screens/vendor_menu_screen.dart';
import '../screens/vendor_order_screen.dart';
import '../screens/login_screen.dart';
import '../database_helper.dart';

class HomeScreen extends StatefulWidget {
  final User user;
  final int initialIndex;
  const HomeScreen({super.key, required this.user, this.initialIndex = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  User? _user;
  String? profileImagePath;

  @override
  void initState() {
    super.initState();
    _loadUser();
    _selectedIndex = widget.initialIndex;
  }

  Future<void> _loadUser() async {
    final db = DatabaseHelper();
    final updatedUser = await db.getUserById(widget.user.id!);
    setState(() {
      _user = updatedUser ?? widget.user;
    });
  }

  Future<void> pickProfileImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        profileImagePath = pickedFile.path;
      });

      final db = DatabaseHelper();
      final updatedUser = widget.user..imageUrl = pickedFile.path;
      await db.updateUser(updatedUser);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile picture updated!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Build screens based on user category
    final List<Widget> screens = [];

    // Only customers get Menu, Cart and Orders tabs
    if (_user!.category == 'Customer') {
      screens.add(MenuScreen(user: _user!));
      screens.add(CartScreen(user: _user!));
      screens.add(OrderScreen(user: _user!)); // Pass full User
    }

    if (_user!.category == 'Admin') {
      screens.add(const AdminUserScreen());
      screens.add(FeedbackViewScreen(user: _user!));
    } else if (_user!.category == 'Vendor') {
      screens.add(VendorMenuScreen());
      screens.add(VendorOrderScreen());
      screens.add(FeedbackViewScreen(user: _user!));
    } else {
      screens.add(FeedbackScreen(user: _user!));
    }

    // Profile screen
    screens.add(SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: GestureDetector(
              onTap: pickProfileImage,
              child: CircleAvatar(
                radius: 50,
                backgroundColor: Colors.grey[300],
                backgroundImage: profileImagePath != null
                    ? FileImage(File(profileImagePath!))
                    : widget.user.imageUrl != null
                        ? FileImage(File(widget.user.imageUrl!))
                        : null,
                child: profileImagePath == null && widget.user.imageUrl == null
                    ? const Icon(Icons.add_a_photo, size: 50, color: Colors.white)
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Center(
            child: Text(
              'Tap to change profile picture',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              'Profile',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 20),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Name'),
            subtitle: Text(_user!.name),
          ),
          ListTile(
            leading: const Icon(Icons.email),
            title: const Text('Email'),
            subtitle: Text(_user!.email),
          ),
          ListTile(
            leading: const Icon(Icons.phone),
            title: const Text('Phone'),
            subtitle: Text(_user!.phone),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Address'),
            subtitle: Text(_user!.address),
          ),
          ListTile(
            leading: const Icon(Icons.category),
            title: const Text('Category'),
            subtitle: Text(_user!.category),
          ),
          // Show 'My Orders' in profile only for customers
          if (_user!.category == 'Customer')
            ListTile(
              leading: const Icon(Icons.receipt_long),
              title: const Text('My Orders'),
              subtitle: const Text('View your past and active orders'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => OrderScreen(user: _user!)), // Pass full User
              ),
            ),
          const SizedBox(height: 20),
          Center(
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              },
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
              style: ElevatedButton.styleFrom(minimumSize: const Size(150, 50)),
            ),
          ),
        ],
      ),
    ));

    // Bottom navigation items
    final List<BottomNavigationBarItem> navItems = [];

    if (_user!.category == 'Customer') {
      navItems.addAll([
        const BottomNavigationBarItem(icon: Icon(Icons.restaurant_menu), label: 'Menu'),
        const BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Cart'),
        const BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Orders'),
      ]);
    }

    if (_user!.category == 'Admin') {
      navItems.addAll([
        const BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Manage Users'),
        const BottomNavigationBarItem(icon: Icon(Icons.feedback), label: 'Feedback'),
      ]);
    } else if (_user!.category == 'Vendor') {
      navItems.addAll([
        const BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'Manage Menu'),
        const BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Orders'),
        const BottomNavigationBarItem(icon: Icon(Icons.feedback), label: 'Feedback'),
      ]);
    } else {
      navItems.add(const BottomNavigationBarItem(icon: Icon(Icons.feedback), label: 'Feedback'));
    }

    navItems.add(const BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Pre-Ordering'),
        actions: [
          if (_user!.category == 'Customer')
            IconButton(
              icon: const Icon(Icons.shopping_cart),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => CartScreen(user: _user!)),
              ),
            ),
        ],
      ),
      body: screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        items: navItems,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
