import 'dart:async';
import 'package:flutter/material.dart';
import '../database_helper.dart';
import '../models/order.dart';
import '../models/user.dart';
import '../screens/payment_screen.dart';

class OrderScreen extends StatefulWidget {
  final User user; // Pass full User object now
  const OrderScreen({super.key, required this.user});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  List<Order> orders = [];
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _loadOrders();
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) => _loadOrders());
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadOrders() async {
    final list = await DatabaseHelper().getOrdersByUser(widget.user.id!);
    setState(() => orders = list);
  }

  // Navigate to PaymentScreen and refresh orders after payment
  Future<void> goToPayment() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentScreen(user: widget.user),
      ),
    );

    if (result == true) {
      // Payment successful, refresh orders
      _loadOrders();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order added successfully!')),
      );
    }
  }

  Widget _buildOrderTile(Order o) {
    final isActive = o.status != OrderStatus.Completed && o.status != OrderStatus.Cancelled;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: ExpansionTile(
        initiallyExpanded: false,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Text('#${o.orderNumber} (ID: ${o.id ?? '-'})')),
            const SizedBox(width: 8),
            Text(
              orderStatusToString(o.status),
              style: TextStyle(color: isActive ? Colors.orange : Colors.green),
            ),
          ],
        ),
        subtitle: Text('${o.date.toLocal()}'.split('.').first),
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Items:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...o.items.map((it) => Text(
                    '${it.name} x${it.quantity} - RM${(it.price * it.quantity).toStringAsFixed(2)}')),
                const SizedBox(height: 8),
                Text('Total: RM${o.total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Status: ${orderStatusToString(o.status)}'),
                const SizedBox(height: 8),
                Text('Payment: ${paymentStatusToString(o.paymentStatus)}'),
                if (o.estPrepMinutes != null || o.estDeliveryMinutes != null)
                  Text('Est: ${o.estPrepMinutes ?? '-'} min prep, ${o.estDeliveryMinutes ?? '-'} min delivery'),
                const SizedBox(height: 8),
                if (o.status == OrderStatus.Completed)
                  const Text('Order has completed', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (o.status == OrderStatus.Pending || o.status == OrderStatus.Accepted)
                      TextButton.icon(
                        onPressed: () => _cancelOrder(o),
                        icon: const Icon(Icons.cancel, color: Colors.red),
                        label: const Text('Cancel', style: TextStyle(color: Colors.red)),
                      ),
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Future<void> _cancelOrder(Order o) async {
    if (!(o.status == OrderStatus.Pending || o.status == OrderStatus.Accepted)) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Order'),
        content: const Text('Are you sure you want to cancel this order?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('No')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Yes')),
        ],
      ),
    );
    if (confirm != true) return;

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Refund Policy'),
        content: const Text('On cancellation you will receive a voucher equivalent to your order value.'),
        actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('OK'))],
      ),
    );

    await DatabaseHelper().cancelOrder(o.id!);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order cancelled')));
    _loadOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: orders.isEmpty
          ? const Center(child: Text('No orders yet'))
          : RefreshIndicator(
              onRefresh: _loadOrders,
              child: ListView.builder(
                padding: const EdgeInsets.only(top: 12, bottom: 24),
                itemCount: orders.length,
                itemBuilder: (_, i) => _buildOrderTile(orders[i]),
              ),
            ),
      // removed FloatingActionButton (Go to Payment) as requested
    );
  }
}
