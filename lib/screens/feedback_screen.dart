import 'package:flutter/material.dart';
import '../dummy_data.dart';
import '../models/feedback.dart';
import '../models/user.dart';

class FeedbackScreen extends StatefulWidget {
  final User user;
  const FeedbackScreen({super.key, required this.user});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  int rating = 5;
  final _commentController = TextEditingController();

  void submitFeedback() {
    final comment = _commentController.text.trim();
    if (comment.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a comment')),
      );
      return;
    }

    final newFeedback = FeedbackEntry(
      id: DummyData.feedbacks.isEmpty ? 1 : DummyData.feedbacks.last.id + 1,
      userId: widget.user.id,
      userName: widget.user.name,
      rating: rating,
      comment: comment,
      date: DateTime.now(),
    );

    DummyData.feedbacks.add(newFeedback);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Feedback submitted successfully')),
    );
    _commentController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Submit Feedback')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Rate our service:', style: TextStyle(fontSize: 18)),
            Row(
              children: List.generate(5, (index) {
                return IconButton(
                  icon: Icon(
                    index < rating ? Icons.star : Icons.star_border,
                    color: Colors.orange,
                  ),
                  onPressed: () => setState(() => rating = index + 1),
                );
              }),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _commentController,
              decoration: const InputDecoration(
                labelText: 'Write your comment',
                border: OutlineInputBorder(),
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: submitFeedback,
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              child: const Text('Submit Feedback'),
            ),
          ],
        ),
      ),
    );
  }
}
