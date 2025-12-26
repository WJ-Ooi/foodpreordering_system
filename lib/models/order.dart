import 'dart:convert';

class OrderItem {
  int menuItemId;
  String name;
  int quantity;
  double price;

  OrderItem({
    required this.menuItemId,
    required this.name,
    required this.quantity,
    required this.price,
  });

  Map<String, dynamic> toMap() => {
        'menuItemId': menuItemId,
        'name': name,
        'quantity': quantity,
        'price': price,
      };

  factory OrderItem.fromMap(Map<String, dynamic> m) => OrderItem(
        menuItemId: m['menuItemId'],
        name: m['name'],
        quantity: m['quantity'],
        price: (m['price'] as num).toDouble(),
      );
}

enum OrderStatus {
  Pending,
  Accepted,
  Preparing,
  ReadyForPickup,
  OutForDelivery,
  Completed,
  Cancelled,
}

enum PaymentStatus { Paid, Unpaid }

String paymentStatusToString(PaymentStatus p) {
  switch (p) {
    case PaymentStatus.Paid:
      return 'Paid';
    case PaymentStatus.Unpaid:
      return 'Unpaid';
  }
}

PaymentStatus paymentStatusFromString(String s) {
  switch (s) {
    case 'Paid':
      return PaymentStatus.Paid;
    case 'Unpaid':
      return PaymentStatus.Unpaid;
    default:
      return PaymentStatus.Unpaid;
  }
}

String orderStatusToString(OrderStatus s) {
  switch (s) {
    case OrderStatus.Pending:
      return 'Pending';
    case OrderStatus.Accepted:
      return 'Accepted';
    case OrderStatus.Preparing:
      return 'Preparing';
    case OrderStatus.ReadyForPickup:
      return 'Ready for Pickup';
    case OrderStatus.OutForDelivery:
      return 'Out for Delivery';
    case OrderStatus.Completed:
      return 'Completed';
    case OrderStatus.Cancelled:
      return 'Cancelled';
  }
}

OrderStatus orderStatusFromString(String s) {
  switch (s) {
    case 'Pending':
      return OrderStatus.Pending;
    case 'Accepted':
      return OrderStatus.Accepted;
    case 'Preparing':
      return OrderStatus.Preparing;
    case 'Ready for Pickup':
      return OrderStatus.ReadyForPickup;
    case 'Out for Delivery':
      return OrderStatus.OutForDelivery;
    case 'Completed':
      return OrderStatus.Completed;
    case 'Cancelled':
      return OrderStatus.Cancelled;
    default:
      return OrderStatus.Pending;
  }
}

class Order {
  int? id;
  int userId;
  String orderNumber;
  DateTime date;
  List<OrderItem> items;
  OrderStatus status;
  PaymentStatus paymentStatus;
  int? estPrepMinutes;
  int? estDeliveryMinutes;

  Order({
    this.id,
    required this.userId,
    required this.orderNumber,
    required this.date,
    required this.items,
    this.status = OrderStatus.Pending,
    this.paymentStatus = PaymentStatus.Paid,
    this.estPrepMinutes,
    this.estDeliveryMinutes,
  });

  double get total => items.fold(0.0, (p, e) => p + e.price * e.quantity);

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'orderNumber': orderNumber,
        'date': date.toIso8601String(),
        'items': jsonEncode(items.map((e) => e.toMap()).toList()),
        'status': orderStatusToString(status),
      'paymentStatus': paymentStatusToString(paymentStatus),
        'estPrepMinutes': estPrepMinutes,
        'estDeliveryMinutes': estDeliveryMinutes,
      };

  factory Order.fromMap(Map<String, dynamic> m) {
    final rawItems = jsonDecode(m['items'] as String) as List<dynamic>;
    return Order(
      id: m['id'],
      userId: m['userId'],
      orderNumber: m['orderNumber'],
      date: DateTime.parse(m['date']),
      items: rawItems.map((e) => OrderItem.fromMap(Map<String, dynamic>.from(e))).toList(),
      status: orderStatusFromString(m['status'] ?? 'Pending'),
      paymentStatus: m['paymentStatus'] != null ? paymentStatusFromString(m['paymentStatus']) : PaymentStatus.Paid,
      estPrepMinutes: m['estPrepMinutes'],
      estDeliveryMinutes: m['estDeliveryMinutes'],
    );
  }
}


