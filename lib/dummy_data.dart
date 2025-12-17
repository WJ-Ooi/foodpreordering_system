import 'models/menu_item.dart';
import 'models/user.dart';
import 'models/cart_item.dart';
import 'models/feedback.dart';

class DummyData {
  static List<MenuItem> menuItems = [
    MenuItem(
      id: 1,
      name: 'Burger',
      imageUrl: 'assets/images/burger.jpg',
      category: 'Main Course',
      price: 12.5,
      description: 'Delicious beef burger with cheese',
      tag: 'Best Seller',
    ),
    MenuItem(
      id: 2,
      name: 'Pasta',
      imageUrl: 'assets/images/pasta.jpg',
      category: 'Main Course',
      price: 10.0,
      description: 'Creamy pasta with tomato sauce',
      tag: 'New',
    ),
  ];

  static List<User> users = [
    User(
      id: 1,
      name: 'John Doe',
      email: 'john@example.com',
      password: '123456',
      phone: '0123456789',
      address: '123 Street',
      securityQuestion: 'Your pet name?',
      securityAnswer: 'Fluffy',
      category: 'Customer',
    ),
    User(
      id: 2,
      name: 'Vendor A',
      email: 'vendor@example.com',
      password: 'password',
      phone: '0987654321',
      address: '456 Street',
      securityQuestion: 'Your favorite color?',
      securityAnswer: 'Blue',
      category: 'Vendor',
    ),
    User(
      id: 3,
      name: 'Admin',
      email: 'admin@example.com',
      password: 'admin123',
      phone: '0112233445',
      address: 'Admin Street',
      securityQuestion: 'Admin question?',
      securityAnswer: 'AdminAnswer',
      category: 'Admin',
    ),
  ];

  static List<CartItem> cartItems = [];
  static List<FeedbackEntry> feedbacks = [];
}
