import 'package:flutter/material.dart';
import '../database_helper.dart';
import '../models/menu_item.dart';
import 'vendor_add_update_menu_screen.dart';
import 'dart:io';

class VendorMenuScreen extends StatefulWidget {
  const VendorMenuScreen({super.key});

  @override
  State<VendorMenuScreen> createState() => _VendorMenuScreenState();
}

class _VendorMenuScreenState extends State<VendorMenuScreen> {
  List<MenuItem> menuItems = [];

  @override
  void initState() {
    super.initState();
    _loadMenu();
  }

  Future<void> _loadMenu() async {
    final db = DatabaseHelper();
    final items = await db.getAllMenuItems();
    setState(() => menuItems = items);
  }

  void deleteMenuItem(BuildContext context, MenuItem item) async {
  // Show confirmation dialog
  final confirm = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Confirm Delete'),
      content: Text('Do you want to delete "${item.name}"?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );

  if (confirm == true) {
    // Delete from database
    await DatabaseHelper().deleteMenuItem(item.id!);

    // Optionally, reload the menu list if you are storing it in state
    final updatedList = await DatabaseHelper().getAllMenuItems();
    setState(() {
      menuItems = updatedList; // assuming _menuItems is your state list
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('"${item.name}" deleted successfully')),
    );
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Menu'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const VendorAddUpdateMenuScreen()),
              );
              if (result == true) _loadMenu();
            },
          ),
        ],
      ),
      body: menuItems.isEmpty
          ? const Center(child: Text('No menu items available'))
          : ListView.builder(
              itemCount: menuItems.length,
              itemBuilder: (_, index) {
                final item = menuItems[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    leading: (item.imageUrl ?? '').isNotEmpty
                        ? Image.file(
                            File(item.imageUrl!),
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                          )
                        : const Icon(Icons.image, size: 50),
                    title: Text(item.name),
                    subtitle: Text('Price: RM${item.price.toStringAsFixed(2)}\nCategory: ${item.category}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => VendorAddUpdateMenuScreen(menuItem: item)),
                            );
                            if (result == true) _loadMenu();
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => deleteMenuItem(context,item),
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
