import 'package:flutter/material.dart';
import '../../data/models/complaint.dart';

class ComplaintInfoCard extends StatelessWidget {
  final Complaint complaint;

  const ComplaintInfoCard({super.key, required this.complaint});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('تفاصيل الشكوى',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(complaint.description ?? 'لا يوجد وصف'),
          ],
        ),
      ),
    );
  }
}
