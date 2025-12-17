import 'package:flutter/material.dart';
import '../dummy_data.dart';
import '../models/user.dart';
import 'admin_add_update_user_screen.dart';

class AdminUserManagementScreen extends StatefulWidget {
  const AdminUserManagementScreen({super.key});

  @override
  State<AdminUserManagementScreen> createState() => _AdminUserManagementScreenState();
}

class _AdminUserManagementScreenState extends State<AdminUserManagementScreen> {
  void deleteUser(User user) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete User'),
        content: Text('Are you sure you want to delete "${user.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                DummyData.users.remove(user);
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('User deleted successfully')),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void editUser(User user) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AdminAddUpdateUserScreen(user: user)),
    );
    setState(() {}); // Refresh the list
  }

  void addUser() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AdminAddUpdateUserScreen()),
    );
    setState(() {}); // Refresh after adding
  }

  @override
  Widget build(BuildContext context) {
    final users = DummyData.users;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Users'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: addUser,
            tooltip: 'Add User',
          ),
        ],
      ),
      body: users.isEmpty
          ? const Center(child: Text('No users found'))
          : ListView.builder(
              itemCount: users.length,
              itemBuilder: (_, index) {
                final user = users[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    title: Text(user.name),
                    subtitle: Text(
                        'Email: ${user.email}\nPhone: ${user.phone}\nCategory: ${user.category}'),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => editUser(user),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => deleteUser(user),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
