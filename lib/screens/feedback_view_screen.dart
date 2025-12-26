import 'package:flutter/material.dart';
import '../dummy_data.dart';
import '../models/user.dart';

class FeedbackViewScreen extends StatelessWidget {
  final User user;
  const FeedbackViewScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final all = DummyData.feedbacks.reversed.toList();
    List feedbacks;
    if (user.category == 'Vendor') {
      feedbacks = all.where((f) => f.recipientType == 'Vendor' && f.recipientId == user.id).toList();
    } else if (user.category == 'Admin') {
      feedbacks = all.where((f) => f.recipientType == 'System').toList();
    } else {
      feedbacks = all; // customers see all for now
    }

    if (feedbacks.isEmpty) {
      return const Center(child: Text('No feedbacks yet'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: feedbacks.length,
      itemBuilder: (_, index) {
        final fb = feedbacks[index];
        final fbUser = DummyData.users.firstWhere((u) => u.id == fb.userId, orElse: () => user);
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            title: Text(fb.comment),
            subtitle: Text('By: ${fbUser.name} - ${fb.date.toLocal()}'.split('.')[0]),
          ),
        );
      },
    );
  }
}
