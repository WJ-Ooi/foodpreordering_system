import 'dart:async';
import 'package:flutter/material.dart';
import '../database_helper.dart';
import '../models/order.dart';

class VendorOrderScreen extends StatefulWidget {
  const VendorOrderScreen({super.key});

  @override
  State<VendorOrderScreen> createState() => _VendorOrderScreenState();
}

class _VendorOrderScreenState extends State<VendorOrderScreen> {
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
    final list = await DatabaseHelper().getAllOrders();
    setState(() => orders = list);
  }

  Future<void> _updateStatus(Order o, OrderStatus status) async {
    await DatabaseHelper().updateOrderStatus(o.id!, orderStatusToString(status));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Order ${o.orderNumber} set to ${orderStatusToString(status)}')));
    _loadOrders();
  }

  Future<void> _updatePaymentStatus(Order o, PaymentStatus p) async {
    final updated = Order(
      id: o.id,
      userId: o.userId,
      orderNumber: o.orderNumber,
      date: o.date,
      items: o.items,
      status: o.status,
      paymentStatus: p,
      estPrepMinutes: o.estPrepMinutes,
      estDeliveryMinutes: o.estDeliveryMinutes,
    );
    await DatabaseHelper().updateOrder(updated);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Order ${o.orderNumber} payment set to ${paymentStatusToString(p)}')));
    _loadOrders();
  }

  Future<void> _setEstTimes(Order o) async {
    final prepController = TextEditingController(text: o.estPrepMinutes?.toString() ?? '');
    final delController = TextEditingController(text: o.estDeliveryMinutes?.toString() ?? '');

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set Estimates'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: prepController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Preparation minutes')),
            TextField(controller: delController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Delivery minutes')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Save')),
        ],
      ),
    );

    if (confirmed == true) {
      final prep = int.tryParse(prepController.text);
      final del = int.tryParse(delController.text);
      final updated = Order(
        id: o.id,
        userId: o.userId,
        orderNumber: o.orderNumber,
        date: o.date,
        items: o.items,
        status: o.status,
        paymentStatus: o.paymentStatus,
        estPrepMinutes: prep,
        estDeliveryMinutes: del,
      );
      await DatabaseHelper().updateOrder(updated);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Estimates saved')));
      _loadOrders();
    }
  }

  Widget _buildRow(Order o) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: ListTile(
        title: Text('#${o.orderNumber} (ID: ${o.id ?? '-'})'),
        subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${o.date.toLocal()}'.split('.').first),
          Text('Total: RM${o.total.toStringAsFixed(2)}'),
          Text('Payment: ${paymentStatusToString(o.paymentStatus)}'),
          if (o.estPrepMinutes != null || o.estDeliveryMinutes != null)
            Text('Est: ${o.estPrepMinutes ?? '-'} min prep, ${o.estDeliveryMinutes ?? '-'} min delivery'),
        ]),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          onSelected: (v) async {
            if (v == 'est') return _setEstTimes(o);
            if (v == 'paid') return _updatePaymentStatus(o, PaymentStatus.Paid);
            if (v == 'unpaid') return _updatePaymentStatus(o, PaymentStatus.Unpaid);
            // map menu choices to statuses
            final map = {
              'Pending': OrderStatus.Pending,
              'Accepted': OrderStatus.Accepted,
              'Preparing': OrderStatus.Preparing,
              'Ready for Pickup': OrderStatus.ReadyForPickup,
              'Out for Delivery': OrderStatus.OutForDelivery,
              'Completed': OrderStatus.Completed,
              'Cancelled': OrderStatus.Cancelled,
            };
            final s = map[v]!;
            await _updateStatus(o, s);
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'Accepted', child: Text('Mark Accepted')),
            const PopupMenuItem(value: 'Preparing', child: Text('Mark Preparing')),
            const PopupMenuItem(value: 'Ready for Pickup', child: Text('Mark Ready for Pickup')),
            const PopupMenuItem(value: 'Out for Delivery', child: Text('Mark Out for Delivery')),
            const PopupMenuItem(value: 'Completed', child: Text('Mark Completed')),
            const PopupMenuItem(value: 'Cancelled', child: Text('Mark Cancelled')),
            const PopupMenuDivider(),
            const PopupMenuItem(value: 'paid', child: Text('Mark Paid')),
            const PopupMenuItem(value: 'unpaid', child: Text('Mark Unpaid')),
            const PopupMenuDivider(),
            const PopupMenuItem(value: 'est', child: Text('Set Estimates')),
          ],
        ),
        onTap: () {
          showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Order Details'),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    ...o.items.map((it) => Text('${it.name} x${it.quantity} - RM${(it.price * it.quantity).toStringAsFixed(2)}')),
                    const SizedBox(height: 10),
                    Text('Total: RM${o.total.toStringAsFixed(2)}'),
                    const SizedBox(height: 8),
                    Text('Status: ${orderStatusToString(o.status)}'),
                            if (o.estPrepMinutes != null || o.estDeliveryMinutes != null)
                              Text('Est: ${o.estPrepMinutes ?? '-'} min prep, ${o.estDeliveryMinutes ?? '-'} min delivery'),
                            const SizedBox(height: 8),
                            Text('Payment: ${paymentStatusToString(o.paymentStatus)}'),
                  ]),
                ),
              ),
              actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Close'))],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vendor Orders'), actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _loadOrders)]),
      body: orders.isEmpty
          ? const Center(child: Text('No orders yet'))
          : ListView.builder(
              padding: const EdgeInsets.only(top: 12, bottom: 24),
              itemCount: orders.length,
              itemBuilder: (_, i) => _buildRow(orders[i]),
            ),
    );
  }
}
