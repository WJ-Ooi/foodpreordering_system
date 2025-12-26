import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../database_helper.dart';
import '../models/user.dart';
import '../models/order.dart';
import '../models/menu_item.dart';
import '../screens/bank_payment_screen.dart';
import 'home_screen.dart';

class PaymentScreen extends StatefulWidget {
  final User user;

  const PaymentScreen({super.key, required this.user});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String paymentType = 'E-Wallet';
  String location = '';
  final paymentTypes = ['E-Wallet', 'Online Banking', 'Cash On Delivery'];
  String? selectedBank;
  final List<String> malaysiaBanks = [
    'Maybank',
    'CIMB',
    'RHB',
    'Public Bank',
    'Bank Islam',
    'Hong Leong',
    'BSN',
    'AmBank',
  ];
  final _locationController = TextEditingController();
  DatabaseHelper db = DatabaseHelper();
  final ImagePicker _picker = ImagePicker();
  File? _paymentScreenshot;

  void pay() async {
    if (location.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Enter pickup location')));
      return;
    }

    // Require screenshot for E-Wallet payments
    if (paymentType == 'E-Wallet' && _paymentScreenshot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please upload payment screenshot for E-Wallet payment',
          ),
        ),
      );
      return;
    }

    // Require bank selection for Online Banking
    if (paymentType == 'Online Banking' &&
        (selectedBank == null || selectedBank!.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a bank for Online Banking'),
        ),
      );
      return;
    }

    final cartItems = await db.getAllCartItemsByUser(widget.user.id!);
    final menuList = await db.getAllMenuItems();

    if (cartItems.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Your cart is empty')));
      return;
    }

    final orderItems = <OrderItem>[];
    for (var c in cartItems) {
      final menu = menuList.firstWhere(
        (m) => m.id == c.menuItemId,
        orElse: () => MenuItem(
          id: 0,
          name: 'Unknown',
          category: '',
          price: 0,
          description: '',
        ),
      );
      orderItems.add(
        OrderItem(
          menuItemId: c.menuItemId,
          name: menu.name,
          quantity: c.quantity,
          price: menu.price,
        ),
      );
    }

    final now = DateTime.now();
    final orderNumber = '${now.millisecondsSinceEpoch}';
    final estPrep = 10 + orderItems.length * 2;
    final estDelivery = 20 + orderItems.length * 1;

    if (paymentType == 'Online Banking') {
      // Navigate to bank-specific payment screen which will finalize the order
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BankPaymentScreen(
            user: widget.user,
            selectedBank: selectedBank!,
            orderItems: orderItems,
            estPrepMinutes: estPrep,
            estDeliveryMinutes: estDelivery,
            orderNumber: orderNumber,
            paymentType: paymentType,
            cartItemIds: cartItems.map((c) => c.id).whereType<int>().toList(),
          ),
        ),
      );
      return;
    }

    // For E-Wallet and COD proceed to create order immediately
    final order = Order(
      userId: widget.user.id!,
      orderNumber: orderNumber,
      date: now,
      items: orderItems,
      status: OrderStatus.Pending,
      paymentStatus: paymentType == 'Cash On Delivery' ? PaymentStatus.Unpaid : PaymentStatus.Paid,
      estPrepMinutes: estPrep,
      estDeliveryMinutes: estDelivery,
    );

    final insertedId = await db.insertOrder(order);

    // Clear only the current user's cart
    for (var item in cartItems) {
      if (item.id != null) await db.deleteCartItem(item.id!);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Payment successful via $paymentType')),
    );

    // Show confirmation with order number and id, then navigate to orders
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Order Placed'),
        content: Text(
          'Your order #$orderNumber has been placed (ID: $insertedId).',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );

    // Navigate to Orders screen so the user can see their new order immediately
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => HomeScreen(user: widget.user, initialIndex: 2)),
      (route) => false,
    );
  }

  Future<void> _pickScreenshot(ImageSource source) async {
    final XFile? picked = await _picker.pickImage(
      source: source,
      imageQuality: 85,
    );
    if (picked == null) return;
    setState(() => _paymentScreenshot = File(picked.path));
  }

  void _showImageSourceActionSheet() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickScreenshot(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take a Photo'),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickScreenshot(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              value: paymentType,
              items: paymentTypes
                  .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                  .toList(),
              onChanged: (v) => setState(() => paymentType = v!),
              decoration: const InputDecoration(labelText: 'Payment Type'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _locationController,
              decoration: const InputDecoration(labelText: 'Pickup Location'),
              onChanged: (v) => location = v,
            ),
            const SizedBox(height: 20),
            if (paymentType == 'E-Wallet')
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ElevatedButton(
                    onPressed: _showImageSourceActionSheet,
                    child: const Text('Upload Payment Screenshot'),
                  ),
                  const SizedBox(height: 12),
                  if (_paymentScreenshot != null)
                    SizedBox(
                      height: 150,
                      child: Image.file(
                        _paymentScreenshot!,
                        fit: BoxFit.contain,
                      ),
                    ),
                ],
              ),
            if (paymentType == 'Online Banking')
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: DropdownButtonFormField<String>(
                  value: selectedBank,
                  items: malaysiaBanks
                      .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                      .toList(),
                  onChanged: (v) => setState(() => selectedBank = v),
                  decoration: const InputDecoration(labelText: 'Select Bank'),
                ),
              ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: pay,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
              child: const Text('Pay Now'),
            ),
          ],
        ),
      ),
    );
  }
}
