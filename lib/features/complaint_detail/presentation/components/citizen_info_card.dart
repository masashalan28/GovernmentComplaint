import 'package:flutter/material.dart';
import '../../data/models/complaint.dart';

class CitizenInfoCard extends StatelessWidget {
  final Complaint complaint;

  const CitizenInfoCard({super.key, required this.complaint});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: const Text('بيانات المواطن'),
        subtitle: Text(
          '${complaint.citizenName}\nرقم الشكوى: ${complaint.id}',
        ),
        leading: const Icon(Icons.person),
      ),
    );
  }
}
