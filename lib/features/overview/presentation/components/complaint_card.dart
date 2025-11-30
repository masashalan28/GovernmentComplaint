import 'package:flutter/material.dart';
import '../../../complaint_detail/data/models/complaint.dart';

class ComplaintCard extends StatelessWidget {
  final Complaint complaint;
  final VoidCallback? onOpen;

  const ComplaintCard({super.key, required this.complaint, this.onOpen});

  Color _statusColor(String s, BuildContext context) {
    switch (s) {
      case 'new':
        return Colors.redAccent;
      case 'in_progress':
        return Colors.orange;
      case 'resolved':
        return Colors.green;
      case 'rejected':
        return Colors.grey;
      default:
        return Theme.of(context).colorScheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onOpen,
        title: Text(complaint.title),
        subtitle: Text('${complaint.citizenName} • ${complaint.department}'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color:
                    _statusColor(complaint.status, context).withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                complaint.status.replaceAll('_', ' ').toUpperCase(),
                style: TextStyle(
                    fontSize: 12,
                    color: _statusColor(complaint.status, context)),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _formatDate(complaint.createdAt),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime d) {
    final now = DateTime.now();
    final diff = now.difference(d);
    if (diff.inDays >= 1) return '${diff.inDays}d ago';
    if (diff.inHours >= 1) return '${diff.inHours}h ago';
    if (diff.inMinutes >= 1) return '${diff.inMinutes}m ago';
    return 'now';
  }
}
