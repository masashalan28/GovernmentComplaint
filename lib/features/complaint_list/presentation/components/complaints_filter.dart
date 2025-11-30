import 'package:flutter/material.dart';

class ComplaintsFilter extends StatelessWidget {
  final Function(String) onSearchChanged;
  final Function(String) onStatusChanged;
  final String selectedStatus;

  const ComplaintsFilter({
    super.key,
    required this.onSearchChanged,
    required this.onStatusChanged,
    required this.selectedStatus,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // حقل البحث
        Expanded(
          child: TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: 'بحث حسب عنوان الشكوى أو اسم المواطن',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onChanged: onSearchChanged,
          ),
        ),

        const SizedBox(width: 12),

        // فلترة  
        DropdownButton<String>(
          value: selectedStatus,
          items: const [
            DropdownMenuItem(value: 'all', child: Text('كل الحالات')),
            DropdownMenuItem(value: 'new', child: Text('جديدة')),
            DropdownMenuItem(value: 'in_progress', child: Text('قيد المعالجة')),
            DropdownMenuItem(value: 'resolved', child: Text('منجزة')),
            DropdownMenuItem(value: 'rejected', child: Text('مرفوضة')),
          ],
          onChanged: (val) {
            if (val != null) onStatusChanged(val);
          },
        ),
      ],
    );
  }
}
