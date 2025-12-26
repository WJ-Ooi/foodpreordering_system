import 'dart:io';
import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/menu_item.dart';
import '../models/user.dart';
import '../database_helper.dart';
import '../dummy_data.dart';
import 'payment_screen.dart';

class CartScreen extends StatefulWidget {
  final User user;

  const CartScreen({super.key, required this.user});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  List<CartItem> cartItems = [];

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  Future<void> _loadCart() async {
  final db = DatabaseHelper();

  // 1. Load cart items
  final items = await db.getAllCartItemsByUser(widget.user.id!);

  // 2. Load all menu items from DB
  final menuList = await db.getAllMenuItems();

  // 3. Map menu items to cart items
  setState(() {
    cartItems = items.map((cartItem) {
      final menuItem = menuList.firstWhere(
        (m) => m.id == cartItem.menuItemId,
        orElse: () => MenuItem(
          id: 0,
          name: 'Deleted Item',
          category: '',
          price: 0,
          description: 'Item no longer exists',
          imageUrl: '',
          
        ),
      );
      cartItem.menuItem = menuItem; // Add this field in CartItem model
      return cartItem;
    }).toList();
  });
}

  double getTotal() {
    double total = 0;
    for (var item in cartItems) {
      final menuItem = item.menuItem ?? DummyData.menuItems.firstWhere(
        (m) => m.id == item.menuItemId,
        orElse: () => MenuItem(
          id: 0,
          name: 'Deleted Item',
          category: '',
          price: 0,
          description: 'Item no longer exists',
          imageUrl: '',
        ),
      );
      total += menuItem.price * item.quantity;
    }
    return total;
  }

  Future<void> _updateQuantity(CartItem item, int newQty) async {
    if (newQty <= 0) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Remove item'),
          content: const Text('Do you want to remove this item from your cart?'),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
            TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Remove')),
          ],
        ),
      );

      if (confirm == true) {
        if (item.id != null) await DatabaseHelper().deleteCartItem(item.id!);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Item removed from cart')));
      } else {
        // User canceled — keep quantity unchanged
        return;
      }
    } else {
      item.quantity = newQty;
      await DatabaseHelper().updateCartItem(item);
    }

    _loadCart();
  }

  Future<void> _clearCart() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear cart'),
        content: const Text('Are you sure you want to remove all items from your cart?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Clear')),
        ],
      ),
    );

    if (confirm == true) {
      await DatabaseHelper().clearCartByUser(widget.user.id!);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cart cleared')));
      _loadCart();
    }
  }

  Future<void> _goToPayment() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PaymentScreen(user: widget.user)),
    );
    _loadCart(); // refresh after payment
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Cart'),
        actions: [
          if (cartItems.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_forever),
              onPressed: _clearCart,
              tooltip: 'Clear Cart',
            ),
        ],
      ),
      body: cartItems.isEmpty
          ? const Center(child: Text('Your cart is empty'))
          : ListView.builder(
              itemCount: cartItems.length,
              itemBuilder: (_, index) {
                final item = cartItems[index];
                final menuItem = item.menuItem ?? DummyData.menuItems.firstWhere(
                  (m) => m.id == item.menuItemId,
                  orElse: () => MenuItem(
                    id: 0,
                    name: 'Deleted Item',
                    category: '',
                    price: 0,
                    description: 'Item no longer exists',
                    imageUrl: '',
                  ),
                );

                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    leading: (menuItem.imageUrl ?? '').isNotEmpty
                        ? Image.file(File(menuItem.imageUrl!), width: 50, height: 50, fit: BoxFit.cover)
                        : const Icon(Icons.image, size: 50),
                    title: Text(menuItem.name),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Portion: ${item.portion}'),
                        Text('Price: \$${(menuItem.price * item.quantity).toStringAsFixed(2)}'),
                      ],
                    ),
                    trailing: SizedBox(
                      width: 120,
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove, color: Colors.red),
                            onPressed: () => _updateQuantity(item, item.quantity - 1),
                          ),
                          Text(item.quantity.toString(), style: const TextStyle(fontSize: 16)),
                          IconButton(
                            icon: const Icon(Icons.add, color: Colors.green),
                            onPressed: () => _updateQuantity(item, item.quantity + 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: cartItems.isEmpty
          ? null
          : Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                onPressed: _goToPayment,
                style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                child: Text('Pay \$${getTotal().toStringAsFixed(2)}'),
              ),
            ),
    );
  }
}
