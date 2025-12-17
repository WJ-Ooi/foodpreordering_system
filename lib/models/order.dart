import 'cart_item.dart';

class Order {
  final List<CartItem> items;
  final String pickupLocation;
  final String paymentType;
  final String? paymentProof;
  final DateTime date;
  String status;

  Order({
    required this.items,
    required this.pickupLocation,
    required this.paymentType,
    this.paymentProof,
    required this.date,
    this.status = 'Pending',
  });
}

class OrderDatabase {
  static List<Order> orders = [];
}
