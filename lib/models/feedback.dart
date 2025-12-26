class FeedbackEntry {
  int? id;
  int userId;
  String userName;
  String? orderId;
  int rating; // 1-5
  String comment;
  DateTime date;
  String recipientType; // 'System' or 'Vendor'
  int? recipientId; // vendor user id when recipientType == 'Vendor'

  FeedbackEntry({
    this.id,
    required this.userId,
    required this.userName,
    this.orderId,
    required this.rating,
    required this.comment,
    required this.date,
    this.recipientType = 'System',
    this.recipientId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'orderId': orderId,
      'rating': rating,
      'comment': comment,
      'recipientType': recipientType,
      'recipientId': recipientId,
      'date': date.toIso8601String(),
    };
  }

  factory FeedbackEntry.fromMap(Map<String, dynamic> map) {
    return FeedbackEntry(
      id: map['id'] as int?,
      userId: map['userId'],
      userName: map['userName'],
      orderId: map['orderId'],
      rating: map['rating'],
      comment: map['comment'],
      recipientType: map['recipientType'] ?? 'System',
      recipientId: map['recipientId'],
      date: DateTime.parse(map['date']),
    );
  }
}
