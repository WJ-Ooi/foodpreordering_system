import 'package:flutter/material.dart';
import '../dummy_data.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String paymentType = 'E-Wallet';
  String location = '';
  final paymentTypes = ['E-Wallet', 'Online Banking', 'Cash On Delivery'];
  final _locationController = TextEditingController();

  void pay() {
    if (location.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a pickup location')));
      return;
    }

    // Simulate payment confirmation
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Payment successful via $paymentType')));
    // Clear cart
    DummyData.cartItems.clear();
    Navigator.popUntil(context, (route) => route.isFirst);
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
              items: paymentTypes.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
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
              ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Upload screenshot feature can be implemented here')));
                  },
                  child: const Text('Upload Payment Screenshot')),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: pay,
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              child: const Text('Pay Now'),
            ),
          ],
        ),
      ),
    );
  }
}
