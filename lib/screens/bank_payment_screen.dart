import 'dart:io';
import 'package:flutter/material.dart';
import '../database_helper.dart';
import '../models/order.dart';
import '../models/user.dart';
import 'home_screen.dart';

class BankPaymentScreen extends StatefulWidget {
  final User user;
  final String selectedBank;
  final List<OrderItem> orderItems;
  final int estPrepMinutes;
  final int estDeliveryMinutes;
  final String orderNumber;
  final String paymentType;
  final List<int> cartItemIds;

  const BankPaymentScreen({
    super.key,
    required this.user,
    required this.selectedBank,
    required this.orderItems,
    required this.estPrepMinutes,
    required this.estDeliveryMinutes,
    required this.orderNumber,
    required this.paymentType,
    required this.cartItemIds,
  });

  @override
  State<BankPaymentScreen> createState() => _BankPaymentScreenState();
}

class _BankPaymentScreenState extends State<BankPaymentScreen> {
  bool _processing = false;

  Future<void> _confirmPayment() async {
    setState(() => _processing = true);
    final now = DateTime.now();
    final order = Order(
      userId: widget.user.id!,
      orderNumber: widget.orderNumber,
      date: now,
      items: widget.orderItems,
      status: OrderStatus.Pending,
      paymentStatus: PaymentStatus.Paid,
      estPrepMinutes: widget.estPrepMinutes,
      estDeliveryMinutes: widget.estDeliveryMinutes,
    );

    final id = await DatabaseHelper().insertOrder(order);

    // clear cart items
    for (var cid in widget.cartItemIds) {
      await DatabaseHelper().deleteCartItem(cid);
    }

    setState(() => _processing = false);

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Order Placed'),
        content: Text('Your order #${widget.orderNumber} has been placed (ID: $id).\nBank: ${widget.selectedBank}'),
        actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('OK'))],
      ),
    );

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => HomeScreen(user: widget.user, initialIndex: 2)),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.orderItems.fold<double>(0.0, (p, e) => p + e.price * e.quantity);
    return Scaffold(
      appBar: AppBar(title: const Text('Online Banking')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bank: ${widget.selectedBank}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            const Text('Please transfer the total amount to the following account details:'),
            const SizedBox(height: 8),
            const Text('Account Name: Food PreOrdering'),
            const Text('Account Number: 1234 5678 9012'),
            const Text('Reference: use your order number'),
            const SizedBox(height: 12),
            Text('Order #: ${widget.orderNumber}'),
            Text('Total: RM${total.toStringAsFixed(2)}'),
            const SizedBox(height: 12),
            const Text('After transferring, tap Confirm Payment to complete your order.'),
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                onPressed: _processing ? null : _confirmPayment,
                child: _processing ? const CircularProgressIndicator() : const Text('Confirm Payment'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
