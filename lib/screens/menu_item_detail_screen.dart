import 'dart:io';
import 'package:flutter/material.dart';
import '../models/menu_item.dart';
import '../models/user.dart';
import '../models/cart_item.dart';
import '../database_helper.dart';

class MenuItemDetailScreen extends StatefulWidget {
  final MenuItem item; // the menu item
  final User user;     // current user

  const MenuItemDetailScreen({super.key, required this.item, required this.user});

  @override
  State<MenuItemDetailScreen> createState() => _MenuItemDetailScreenState();
}

class _MenuItemDetailScreenState extends State<MenuItemDetailScreen> {
  int selectedQty = 1;
  String selectedPortion = 'Small';
  final List<String> portions = ['Small', 'Medium', 'Large'];

  void addToCart() async {
    final db = DatabaseHelper();
    final cartItem = CartItem(
      id: 0,
      userId: widget.user.id!,
      menuItemId: widget.item.id!,
      quantity: selectedQty,
      portion: selectedPortion,
    );

    await db.insertCartItem(cartItem);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Added to cart')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.item.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            widget.item.imageUrl != null && widget.item.imageUrl!.isNotEmpty
                ? Image.file(File(widget.item.imageUrl!), height: 200, fit: BoxFit.cover)
                : Container(
                    height: 200,
                    color: Colors.grey[300],
                    child: const Icon(Icons.image, size: 100),
                  ),
            const SizedBox(height: 16),
            Text(widget.item.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('\$${widget.item.price.toStringAsFixed(2)}', style: const TextStyle(fontSize: 20, color: Colors.green)),
            const SizedBox(height: 16),
            Text(widget.item.description),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Quantity:'),
                const SizedBox(width: 10),
                DropdownButton<int>(
                  value: selectedQty,
                  items: List.generate(10, (i) => i + 1)
                      .map((e) => DropdownMenuItem(value: e, child: Text('$e')))
                      .toList(),
                  onChanged: (v) => setState(() => selectedQty = v!),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Portion:'),
                const SizedBox(width: 10),
                DropdownButton<String>(
                  value: selectedPortion,
                  items: portions.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                  onChanged: (v) => setState(() => selectedPortion = v!),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: addToCart,
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              child: const Text('Add to Cart'),
            ),
          ],
        ),
      ),
    );
  }
}
