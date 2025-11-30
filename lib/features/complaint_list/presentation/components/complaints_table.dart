import 'package:flutter/material.dart';
import 'package:governmentcomplaint/utils/status_helper.dart';
import '../../../complaint_detail/data/models/complaint.dart';
import '../../../../constants/colors.dart';

class ComplaintsTable extends StatelessWidget {
  final List<Complaint> complaints;
  final Function(Complaint) onOpenDetails;

  const ComplaintsTable({
    super.key,
    required this.complaints,
    required this.onOpenDetails,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(AppColors.primary.withOpacity(0.1)),
        columnSpacing: 24,
        dataRowHeight: 56,
        headingTextStyle: const TextStyle(fontWeight: FontWeight.bold),
        columns: const [
          DataColumn(label: Text('رقم')),
          DataColumn(label: Text('العنوان')),
          DataColumn(label: Text('المواطن')),
          DataColumn(label: Text('الحالة')),
          DataColumn(label: Text('التاريخ')),
          DataColumn(label: Text('إجراء')),
        ],
        rows: complaints.map((c) {
          return DataRow(cells: [
            DataCell(Text(c.id)),
            DataCell(Text(c.title)),
            DataCell(Text(c.citizenName)),
            DataCell(_statusBadge(c.status)),
            DataCell(Text(c.createdAt.toString().split(' ')[0])),
            DataCell(
              TextButton(
                onPressed: () => onOpenDetails(c),
                child: const Text('تفاصيل'),
              ),
            ),
          ]);
        }).toList(),
      ),
    );
  }

  /// هي مشان اعرض حالة الشكوى بلون 
static Widget _statusBadge(String status) {
  final color = StatusHelper.getStatusColor(status);   

  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: color.withOpacity(0.15),
      border: Border.all(color: color),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      StatusHelper.getStatusLabel(status), 
      style: TextStyle(color: color, fontSize: 11),
    ),
  );
}
}