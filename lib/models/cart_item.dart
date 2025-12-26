import 'menu_item.dart';

class CartItem {
  int? id;
  int userId;   
  int menuItemId;
  int quantity;
  String portion;
  MenuItem? menuItem;

  CartItem({
    this.id,
    required this.userId,
    required this.menuItemId,
    required this.quantity,
    required this.portion,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'menuItemId': menuItemId,
        'quantity': quantity,
        'portion': portion,
      };

  factory CartItem.fromMap(Map<String, dynamic> map) => CartItem(
        id: map['id'],
        userId: map['userId'],
        menuItemId: map['menuItemId'],
        quantity: map['quantity'],
        portion: map['portion'],
      );
}
