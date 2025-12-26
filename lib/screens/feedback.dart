class FeedbackEntry {
  int id;
  int userId;
  String userName;
  int rating;
  String comment;
  DateTime date;
  int? orderId;

  FeedbackEntry({
    required this.id,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.date,
    this.orderId,
  });
}
