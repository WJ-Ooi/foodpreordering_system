// lib/models/feedback.dart
class FeedbackEntry {
  final int id;
  final int userId;
  final String userName;
  final String? orderId;
  final int rating; // 1-5 stars
  final String comment;
  final DateTime date;

  FeedbackEntry({
    required this.id,
    required this.userId,
    required this.userName,
    this.orderId,
    required this.rating,
    required this.comment,
    required this.date,
  });
}

class FeedbackDatabase {
  static List<FeedbackEntry> feedbacks = [];
}
