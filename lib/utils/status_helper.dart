import 'package:flutter/material.dart';
class StatusHelper{


static String getStatusLabel(String status) {
  switch (status) {
    case 'new':
      return 'جديدة';
    case 'in_progress':
      return 'قيد المعالجة';
    case 'need_info':
      return 'بانتظار معلومات إضافية';
    case 'resolved':
      return 'منجزة';
    case 'rejected':
      return 'مرفوضة';
    default:
      return status;
  }
}
static String getActionMessage(String status) {
  switch (status) {
    case 'new':
      return 'تم إنشاء الشكوى';
    case 'in_progress':
      return 'تم تحويل الحالة إلى: قيد المعالجة';
    case 'need_info':
      return 'تم طلب معلومات إضافية من المواطن';
    case 'resolved':
      return 'تم إغلاق الشكوى (منجزة)';
    case 'rejected':
      return 'تم رفض الشكوى';
    default:
      return 'تم تحديث حالة الشكوى';
  }
}

static Color getStatusColor(String status) {
  switch (status) {
    case 'new':
      return Colors.red;
    case 'in_progress':
      return Colors.orange;
    case 'need_info':
      return Colors.blueGrey;
    case 'resolved':
      return Colors.green;
    case 'rejected':
      return Colors.grey;
    default:
      return Colors.blue;
  }
  
}
}