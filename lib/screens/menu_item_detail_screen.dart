import 'package:flutter/material.dart';
import '../dummy_data.dart';
import '../models/menu_item.dart';
import '../models/cart_item.dart';
import 'cart_screen.dart';

class MenuItemDetailScreen extends StatefulWidget {
  final MenuItem menuItem;
  const MenuItemDetailScreen({super.key, required this.menuItem});

  @override
  State<MenuItemDetailScreen> createState() => _MenuItemDetailScreenState();
}

class _MenuItemDetailScreenState extends State<MenuItemDetailScreen> {
  int quantity = 1;
  String portion = 'Small';
  final portions = ['Small', 'Medium', 'Large'];

  void addToCart() {
    DummyData.cartItems.add(CartItem(menuItem: widget.menuItem, quantity: quantity, portion: portion));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to cart')));
    Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.menuItem;
    return Scaffold(
      appBar: AppBar(title: Text(item.name)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Image.network(item.imageUrl, height: 200, fit: BoxFit.cover),
            const SizedBox(height: 10),
            Text(item.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text('Category: ${item.category}'),
            Text('Price: \$${item.price.toStringAsFixed(2)}'),
            if (item.tag != null) Text('Tag: ${item.tag!}', style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 10),
            Text(item.description),
            const SizedBox(height: 20),
            Row(
              children: [
                const Text('Portion: '),
                DropdownButton<String>(
                  value: portion,
                  items: portions.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                  onChanged: (v) => setState(() => portion = v!),
                ),
                const SizedBox(width: 20),
                const Text('Qty: '),
                IconButton(icon: const Icon(Icons.remove), onPressed: () => setState(() => quantity = quantity > 1 ? quantity - 1 : 1)),
                Text('$quantity'),
                IconButton(icon: const Icon(Icons.add), onPressed: () => setState(() => quantity++)),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: addToCart, child: const Text('Add to Cart')),
          ],
        ),
      ),
    );
  }
}
