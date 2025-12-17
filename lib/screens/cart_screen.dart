import 'package:flutter/material.dart';
import '../dummy_data.dart';
import 'payment_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  void removeItem(int index) {
    setState(() {
      DummyData.cartItems.removeAt(index);
    });
  }

  void updateQuantity(int index, int quantity) {
    if (quantity < 1) return;
    setState(() {
      DummyData.cartItems[index].quantity = quantity;
    });
  }

  double get total => DummyData.cartItems.fold(
      0, (sum, item) => sum + item.menuItem.price * item.quantity);

  @override
  Widget build(BuildContext context) {
    final cartItems = DummyData.cartItems;

    return Scaffold(
      appBar: AppBar(title: const Text('My Cart')),
      body: cartItems.isEmpty
          ? const Center(child: Text('Your cart is empty'))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: cartItems.length,
                    itemBuilder: (_, index) {
                      final item = cartItems[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: ListTile(
                          leading: Image.network(item.menuItem.imageUrl, width: 50, height: 50, fit: BoxFit.cover),
                          title: Text(item.menuItem.name),
                          subtitle: Text('Portion: ${item.portion}\nPrice: \$${item.menuItem.price.toStringAsFixed(2)}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove),
                                onPressed: () => updateQuantity(index, item.quantity - 1),
                              ),
                              Text('${item.quantity}'),
                              IconButton(
                                icon: const Icon(Icons.add),
                                onPressed: () => updateQuantity(index, item.quantity + 1),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => removeItem(index),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text('Total: \$${total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () {
                          if (cartItems.isEmpty) return;
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const PaymentScreen()));
                        },
                        style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                        child: const Text('Proceed to Payment'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
