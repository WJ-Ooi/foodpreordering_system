import 'package:flutter/material.dart';
import '../dummy_data.dart';
import '../models/feedback.dart';
import '../database_helper.dart';
import '../models/user.dart';

class FeedbackScreen extends StatefulWidget {
  final User user;
  const FeedbackScreen({super.key, required this.user});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _feedbackController = TextEditingController();
  int _rating = 5;
  String _recipientType = 'System';
  int? _selectedVendorId;
  List<User> _vendors = [];

  @override
  void initState() {
    super.initState();
    _loadVendors();
  }

  Future<void> _loadVendors() async {
    final db = DatabaseHelper();
    final users = await db.getAllUsers();
    setState(() => _vendors = users.where((u) => u.category == 'Vendor').toList());
  }

  void submitFeedback() {
    final text = _feedbackController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cannot submit empty feedback')));
      return;
    }

    final newFeedback = FeedbackEntry(
      id: null,
      userId: widget.user.id!,
      userName: widget.user.name,
      orderId: null,
      rating: _rating,
      comment: text,
      date: DateTime.now(),
      recipientType: _recipientType,
      recipientId: _recipientType == 'Vendor' ? _selectedVendorId : null,
    );

    // save to DB and also to DummyData for immediate UI demo
    DatabaseHelper().insertFeedback(newFeedback);
    DummyData.feedbacks.add(newFeedback);
    _feedbackController.clear();

    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Feedback submitted')));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              final idx = i + 1;
              return IconButton(
                onPressed: () => setState(() => _rating = idx),
                icon: Icon(
                  _rating >= idx ? Icons.star : Icons.star_border,
                  color: Colors.amber,
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text('Send to: '),
              const SizedBox(width: 12),
              DropdownButton<String>(
                value: _recipientType,
                items: ['System', 'Vendor'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) => setState(() => _recipientType = v!),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_recipientType == 'Vendor')
            DropdownButtonFormField<int>(
              value: _selectedVendorId,
              items: _vendors.map((v) => DropdownMenuItem(value: v.id, child: Text(v.name))).toList(),
              onChanged: (v) => setState(() => _selectedVendorId = v),
              decoration: const InputDecoration(labelText: 'Select Vendor'),
            ),
          const SizedBox(height: 8),
          TextField(
            controller: _feedbackController,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'Your Feedback',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: submitFeedback,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
            child: const Text('Submit Feedback'),
          ),
        ],
      ),
    );
  }
}
