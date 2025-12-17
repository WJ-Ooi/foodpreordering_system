import 'package:flutter/material.dart';
import '../models/user.dart';
import 'menu_screen.dart';
import 'cart_screen.dart';
import 'feedback_screen.dart';
import 'feedback_view_screen.dart';
import 'admin_user_screen.dart';
import 'vendor_menu_screen.dart';
import 'login_screen.dart'; // import LoginScreen for logout

class HomeScreen extends StatefulWidget {
  final User user;
  const HomeScreen({super.key, required this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    // Define screens based on user category
    final List<Widget> screens = [
      MenuScreen(user: widget.user),
      const CartScreen(),
      if (widget.user.category == 'Admin') ...[
        const AdminUserScreen(),
        FeedbackViewScreen(user: widget.user),
      ] else if (widget.user.category == 'Vendor') ...[
        VendorMenuScreen(),
        FeedbackViewScreen(user: widget.user),
      ] else ...[
        FeedbackScreen(user: widget.user),
      ],
      // Profile page with logout button
      Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Profile Page - ${widget.user.name}', style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                // Logout: go back to login screen and remove all previous routes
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
          ],
        ),
      ),
    ];

    // Adjust BottomNavigationBar items dynamically
    final List<BottomNavigationBarItem> navItems = [
      const BottomNavigationBarItem(icon: Icon(Icons.restaurant_menu), label: 'Menu'),
      const BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Cart'),
    ];

    if (widget.user.category == 'Admin') {
      navItems.addAll([
        const BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Manage Users'),
        const BottomNavigationBarItem(icon: Icon(Icons.feedback), label: 'Feedback'),
      ]);
    } else if (widget.user.category == 'Vendor') {
      navItems.addAll([
        const BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'Manage Menu'),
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
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen())),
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
