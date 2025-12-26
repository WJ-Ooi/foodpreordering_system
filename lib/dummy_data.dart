import '../models/menu_item.dart';
import '../models/user.dart';
import '../models/cart_item.dart';
import '../models/feedback.dart';

class DummyData {
  // Menu items: initially empty, user/vendor will add images via picker
  static List<MenuItem> menuItems = [];

  // Users: pre-defined for login demo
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
      imageUrl: null, // optional user profile image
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
      imageUrl: null,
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
      imageUrl: null,
    ),
  ];

  // Cart items
  static List<CartItem> cartItems = [];

  // Feedbacks
  static List<FeedbackEntry> feedbacks = [];
}
