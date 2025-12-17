import 'menu_item.dart';

class CartItem {
  MenuItem menuItem;
  int quantity;
  String portion;

  CartItem({
    required this.menuItem,
    required this.quantity,
    required this.portion,
  });
}
