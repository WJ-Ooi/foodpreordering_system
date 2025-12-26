import 'dart:io';
import 'package:flutter/material.dart';
import '../database_helper.dart';
import '../models/user.dart';
import '../models/menu_item.dart';
import 'menu_item_detail_screen.dart';

class MenuScreen extends StatefulWidget {
  final User user;
  const MenuScreen({super.key, required this.user});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  List<MenuItem> menuItems = [];

  @override
  void initState() {
    super.initState();
    _loadMenuItems();
  }

  Future<void> _loadMenuItems() async {
    final db = DatabaseHelper();
    final items = await db.getAllMenuItems();
    setState(() {
      menuItems = items;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Group menu items by category
    final Map<String, List<MenuItem>> categorized = {};
    for (var item in menuItems) {
      categorized[item.category] = (categorized[item.category] ?? [])..add(item);
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: categorized.entries.map((entry) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(entry.key, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.75,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: entry.value.length,
              itemBuilder: (_, index) {
                final item = entry.value[index];
                return GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MenuItemDetailScreen(item: item, user: widget.user),
                    ),
                  ),
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                              ? Image.file(File(item.imageUrl!), fit: BoxFit.cover)
                              : Container(color: Colors.grey[300], child: const Icon(Icons.image, size: 50)),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              Text('RM${item.price.toStringAsFixed(2)}'),
                              if (item.tag != null)
                                Container(
                                  margin: const EdgeInsets.only(top: 4),
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(4)),
                                  child: Text(item.tag!, style: const TextStyle(color: Colors.white, fontSize: 12)),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        );
      }).toList(),
    );
  }
}
