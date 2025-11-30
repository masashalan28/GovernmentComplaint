import 'package:flutter/material.dart';
import '../../data/models/complaint.dart';
import '../../logic/complaint_detail_cubit.dart';

class ActionButtons extends StatelessWidget {
  final Complaint complaint;
  final ComplaintDetailCubit cubit;

  const ActionButtons({
    super.key,
    required this.complaint,
    required this.cubit,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ElevatedButton.icon(
          onPressed: () => _showChangeStatusDialog(context),
          icon: const Icon(Icons.change_circle),
          label: const Text('تغيير الحالة'),
        ),
        const SizedBox(width: 12),
        OutlinedButton.icon(
          onPressed: () => _showAddNoteDialog(context),
          icon: const Icon(Icons.note_add),
          label: const Text('إضافة ملاحظة'),
        ),
      ],
    );
  }

  /// 🔹 نافذة تعديل الحالة
  void _showChangeStatusDialog(BuildContext context) {
    String selectedStatus = complaint.status;
    final TextEditingController noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('تغيير حالة الشكوى'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: selectedStatus,
                decoration: const InputDecoration(labelText: 'اختر الحالة'),
                items: const [
                  DropdownMenuItem(value: 'new', child: Text('جديدة')),
                  DropdownMenuItem(value: 'in_progress', child: Text('قيد المعالجة')),
                  DropdownMenuItem(value: 'need_info', child: Text('بحاجة لمعلومات')),
                  DropdownMenuItem(value: 'resolved', child: Text('منجزة')),
                  DropdownMenuItem(value: 'rejected', child: Text('مرفوضة')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedStatus = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'ملاحظة (اختياري)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                
                try {
                  // إظهار مؤشر تحميل
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('جاري تحديث الحالة...'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                  
                  await cubit.changeStatus(
                    complaint.id,
                    selectedStatus,
                    note: noteController.text.isEmpty ? null : noteController.text,
                  );
                  
                  // إظهار رسالة نجاح
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تم تحديث الحالة بنجاح'),
                        backgroundColor: Colors.green,
                        duration: Duration(seconds: 2),
                      ),
                    );
                  }
                } catch (e) {
                  // إظهار رسالة خطأ
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('فشل في تحديث الحالة: $e'),
                        backgroundColor: Colors.red,
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  }
                }
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  /// 🔹 نافذة إضافة الملاحظة
  void _showAddNoteDialog(BuildContext context) {
    final TextEditingController noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('إضافة ملاحظة داخلية'),
        content: TextField(
          controller: noteController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'اكتب الملاحظة هنا',
            hintText: 'سيتم حفظ الملاحظة في سجل الإجراءات',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              final note = noteController.text.trim();
              
              if (note.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('الرجاء إدخال ملاحظة'),
                    backgroundColor: Colors.orange,
                  ),
                );
                return;
              }

              Navigator.pop(context);

              try {
                // إظهار مؤشر تحميل
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('جاري حفظ الملاحظة...'),
                    duration: Duration(seconds: 1),
                  ),
                );

                await cubit.addNote(note);

                // إظهار رسالة نجاح
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم إضافة الملاحظة بنجاح'),
                      backgroundColor: Colors.green,
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              } catch (e) {
                // إظهار رسالة خطأ
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('فشل في إضافة الملاحظة: $e'),
                      backgroundColor: Colors.red,
                      duration: const Duration(seconds: 3),
                    ),
                  );
                }
              }
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }
}
