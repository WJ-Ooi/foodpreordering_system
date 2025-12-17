import 'package:flutter/material.dart';
import '../dummy_data.dart';
import '../models/user.dart';

class FeedbackViewScreen extends StatelessWidget {
  final User user;
  const FeedbackViewScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final feedbacks = DummyData.feedbacks;

    return Scaffold(
      body: feedbacks.isEmpty
          ? const Center(child: Text('No feedback yet'))
          : ListView.builder(
              itemCount: feedbacks.length,
              itemBuilder: (_, index) {
                final fb = feedbacks[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    title: Text('${fb.userName} - ${fb.rating} ⭐'),
                    subtitle: Text(fb.comment),
                    trailing: Text('${fb.date.month}/${fb.date.day}/${fb.date.year}'),
                  ),
                );
              },
            ),
    );
  }
}
