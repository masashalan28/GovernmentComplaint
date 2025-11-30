import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/models/timeline_entry.dart';

class TimelineWidget extends StatelessWidget {
  final List<TimelineEntry> timeline;

  const TimelineWidget({super.key, required this.timeline});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'سجل الإجراءات',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 16),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: timeline.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                return _buildTimelineItem(context, timeline[index]);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineItem(BuildContext context, TimelineEntry entry) {
    final (icon, color) = _getIconAndColor(entry.eventType);
    final formattedDate = _formatDateTime(entry.dateTime);

    return ExpansionTile(
      leading: Icon(icon, color: color, size: 28),
      title: Text(
        entry.action,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
      ),
      subtitle: Text(
        '${entry.actor ?? 'غير معروف'} • $formattedDate',
        style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blue.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.info_outline,
              color: Colors.blue.shade700,
              size: 16,
            ),
            const SizedBox(width: 4),
            Text(
              'تفاصيل',
              style: TextStyle(
                color: Colors.blue.shade700,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down,
              color: Colors.blue.shade700,
              size: 18,
            ),
          ],
        ),
      ),
      controlAffinity: ListTileControlAffinity.trailing,
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // معلومات المستخدم
              if (entry.userDetails != null) ...[
                _buildSectionTitle('معلومات المستخدم'),
                _buildUserInfo(entry.userDetails!),
                const SizedBox(height: 16),
              ],

              // التغييرات
              // if (entry.changes != null && entry.changes!.isNotEmpty) ...[
              // _buildSectionTitle('التغييرات'),
              // ...entry.changes!.map((change) => _buildChangeItem(change)),
              // const SizedBox(height: 16),
              //],

              // الملاحظة
              if (entry.note != null && entry.note!.isNotEmpty) ...[
                _buildSectionTitle('الملاحظة'),
                _buildNoteCard(entry.note!),
                const SizedBox(height: 16),
              ],

              // تفاصيل التغييرات (فقط الحقول التي تغيرت)
              if (entry.oldSnapshot != null && entry.newSnapshot != null) ...[
                _buildSectionTitle('تفاصيل التغييرات'),
                ..._buildChangedFields(entry.oldSnapshot!, entry.newSnapshot!),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 14,
          color: Colors.blue,
        ),
      ),
    );
  }

  Widget _buildUserInfo(Map<String, dynamic> userDetails) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow(
              'الاسم',
              '${userDetails['first_name'] ?? ''} ${userDetails['last_name'] ?? ''}'
                  .trim()),
          if (userDetails['email'] != null)
            _buildInfoRow('البريد الإلكتروني', userDetails['email']),
          if (userDetails['phone'] != null)
            _buildInfoRow('الهاتف', userDetails['phone']),
          if (userDetails['role'] != null)
            _buildInfoRow('الدور', _getRoleLabel(userDetails['role'])),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildChangeItem(String change) {
    Color changeColor = Colors.blue;
    IconData changeIcon = Icons.edit;

    if (change.contains('تم إضافة')) {
      changeColor = Colors.green;
      changeIcon = Icons.add_circle;
    } else if (change.contains('تم حذف')) {
      changeColor = Colors.red;
      changeIcon = Icons.remove_circle;
    } else if (change.contains('تم تغيير')) {
      changeColor = Colors.orange;
      changeIcon = Icons.sync;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: changeColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: changeColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(changeIcon, color: changeColor, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              change,
              style: TextStyle(color: changeColor.withOpacity(0.9)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteCard(String note) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.amber.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.note, color: Colors.amber.shade700, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(note)),
        ],
      ),
    );
  }

  /// بناء قائمة الحقول التي تغيرت فقط
  List<Widget> _buildChangedFields(
    Map<String, dynamic> oldSnapshot,
    Map<String, dynamic> newSnapshot,
  ) {
    final changedFields = <Widget>[];
    final allKeys = <String>{
      ...oldSnapshot.keys,
      ...newSnapshot.keys,
    };

    for (final key in allKeys) {
      // تجاهل الحقول التي لا نريد عرضها
      if (key == 'id' ||
          key == 'created_at' ||
          key == 'updated_at' ||
          key == 'locked_by' ||
          key == 'locked_until') {
        continue;
      }

      final oldValue = oldSnapshot[key];
      final newValue = newSnapshot[key];

      // فقط الحقول التي تغيرت
      if (oldValue != newValue) {
        // للملاحظة: إذا كانت القديمة فارغة/null والجديدة موجودة، نعرضها كإضافة فقط
        final isNoteField = key == 'note';
        final isNewNote = isNoteField && 
            (oldValue == null || oldValue.toString().trim().isEmpty) && 
            newValue != null && 
            newValue.toString().trim().isNotEmpty;
        
        // إذا كانت ملاحظة جديدة (إضافة)، نعرضها كإضافة فقط بدون القديمة
        final showOldValue = !isNewNote && oldValue != null;
        
        changedFields.add(
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isNewNote 
                  ? Colors.green.withOpacity(0.1)
                  : Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isNewNote 
                    ? Colors.green.withOpacity(0.3)
                    : Colors.blue.withOpacity(0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isNewNote ? Icons.add_circle : Icons.edit,
                      color: isNewNote ? Colors.green : Colors.blue,
                      size: 10,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isNewNote 
                          ? 'تم إضافة ${_getFieldLabel(key)}'
                          : _getFieldLabel(key),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                        color: isNewNote ? Colors.green.shade700 : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                if (showOldValue)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.remove_circle,
                        color: Colors.red,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _formatValue(oldValue),
                          style: TextStyle(
                            color: Colors.red.shade700,
                            decoration: TextDecoration.lineThrough,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                if (showOldValue && newValue != null)
                  const SizedBox(height: 4),
                if (newValue != null)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        isNewNote ? Icons.add_circle : Icons.add_circle,
                        color: Colors.green,
                        size: 10,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _formatValue(newValue),
                          style: TextStyle(
                            color: Colors.green.shade700,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      }
    }

    return changedFields;
  }

  (IconData, Color) _getIconAndColor(String eventType) {
    switch (eventType) {
      case 'created':
        return (Icons.add_circle, Colors.blue);
      case 'status_changed':
        return (Icons.edit, Colors.orange);
      case 'updated':
        return (Icons.sync, Colors.purple);
      case 'transferred':
        return (Icons.forward, Colors.indigo);
      case 'assigned':
        return (Icons.person_add, Colors.teal);
      default:
        return (Icons.info, Colors.grey);
    }
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'منذ لحظات';
        }
        return 'منذ ${difference.inMinutes} دقيقة';
      }
      return 'منذ ${difference.inHours} ساعة';
    } else if (difference.inDays == 1) {
      return 'أمس';
    } else if (difference.inDays < 7) {
      return 'منذ ${difference.inDays} أيام';
    }

    final formatter = DateFormat('yyyy/MM/dd HH:mm');
    return formatter.format(dateTime);
  }

  String _getRoleLabel(String role) {
    switch (role) {
      case 'user':
        return 'مستخدم';
      case 'admin':
        return 'مدير';
      case 'employee':
        return 'موظف';
      default:
        return role;
    }
  }

  String _getFieldLabel(String field) {
    switch (field) {
      case 'status':
        return 'الحالة';
      case 'note':
        return 'الملاحظة';
      case 'title':
        return 'العنوان';
      case 'description':
        return 'الوصف';
      case 'organization_id':
        return 'المنظمة';
      case 'type':
        return 'النوع';
      case 'location':
        return 'الموقع';
      case 'locked_by':
        return 'محجوزة بواسطة';
      case 'locked_until':
        return 'محجوزة حتى';
      default:
        return field;
    }
  }

  String _formatValue(dynamic value) {
    if (value == null) return 'فارغ';
    if (value is String) {
      if (['new', 'in_progress', 'resolved', 'rejected', 'need_info']
          .contains(value)) {
        return _getStatusLabel(value);
      }
      return value;
    }
    return value.toString();
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'new':
        return 'جديدة';
      case 'in_progress':
        return 'قيد المعالجة';
      case 'resolved':
        return 'تم الحل';
      case 'rejected':
        return 'مرفوضة';
      case 'need_info':
        return 'بحاجة لمعلومات';
      default:
        return status;
    }
  }
}
