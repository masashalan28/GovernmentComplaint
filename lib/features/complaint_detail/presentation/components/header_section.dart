import 'package:flutter/material.dart';
import '../../data/models/complaint.dart';
import '../../../../constants/colors.dart';

class HeaderSection extends StatelessWidget {
  final Complaint complaint;

  const HeaderSection({super.key, required this.complaint});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          complaint.title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
        ),
        _statusBadge(complaint.status),
      ],
    );
  }

  Widget _statusBadge(String status) {
    Color color;
    switch (status) {
      case 'new':
        color = Colors.red;
        break;
      case 'in_progress':
        color = Colors.orange;
        break;
      case 'need_info': // 🟢 الحالة الجديدة
        color = Colors.blueGrey;
        break;
      case 'resolved':
        color = Colors.green;
        break;
      case 'rejected':
        color = Colors.grey;
        break;
      default:
        color = Colors.blue;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(status.toUpperCase(), style: TextStyle(color: color)),
    );
  }
}
