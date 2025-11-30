import '../../../../services/api_service.dart';
import '../models/complaint.dart';
import '../models/timeline_entry.dart';

class ComplaintRepository {
  const ComplaintRepository();

  /// جلب تفاصيل الشكوى
  /// إذا كانت الشكوى تحتوي على histories، نستخدمها مباشرة
  /// وإلا نجلب من API
  Future<Complaint> fetchComplaintById(String id,
      {Complaint? existingComplaint}) async {
    // إذا كانت الشكوى موجودة ولديها histories، نستخدمها مباشرة
    if (existingComplaint != null && existingComplaint.histories.isNotEmpty) {
      return existingComplaint;
    }

    // وإلا نجلب من API
    return ApiService.getComplaintById(id);
  }

  /// تحديث حالة الشكوى
  Future<Complaint> updateComplaintStatus({
    required String complaintId,
    required String newStatus,
    String? note,
  }) async {
    return ApiService.updateComplaintStatus(
      complaintId: complaintId,
      newStatus: newStatus,
      note: note,
    );
  }

  /// إضافة ملاحظة للشكوى (بدون تغيير الحالة)
  Future<Complaint> addNoteToComplaint({
    required String complaintId,
    required String note,
    required String currentStatus,
  }) async {
    return ApiService.addNoteToComplaint(
      complaintId: complaintId,
      note: note,
      currentStatus: currentStatus,
    );
  }

  /// قفل الشكوى للمعالجة
  Future<bool> lockComplaint(String complaintId) async {
    return ApiService.lockComplaint(complaintId);
  }

  /// إلغاء قفل الشكوى
  Future<bool> unlockComplaint(String complaintId) async {
    return ApiService.unlockComplaint(complaintId);
  }

  /// تحويل histories من Complaint إلى TimelineEntry
  /// يستخدم histories التي تأتي مع الشكوى من API
  List<TimelineEntry> buildTimelineForComplaint(Complaint complaint) {
    // إذا كانت histories موجودة، نستخدمها
    if (complaint.histories.isNotEmpty) {
      return ApiService.historiesToTimeline(complaint.histories);
    }

    // إذا لم تكن موجودة، ننشئ timeline افتراضي
    return [
      TimelineEntry(
        action: 'تم إنشاء الشكوى',
        actor: complaint.citizenName,
        dateTime: complaint.createdAt,
        eventType: 'created',
      ),
      TimelineEntry(
        action: 'الحالة الحالية: ${complaint.status}',
        actor: complaint.department,
        dateTime: DateTime.now(),
        eventType: 'status_changed',
      ),
    ];
  }

  /// استخراج الملاحظات الداخلية من histories
  /// نستخرج جميع الملاحظات من history entries التي تحتوي على note
  List<String> extractInternalNotesFromHistories(Complaint complaint) {
    final notes = <String>[];

    if (complaint.histories.isEmpty) {
      return notes;
    }

    // نمر على جميع histories ونستخرج الملاحظات
    for (final history in complaint.histories) {
      // استخراج note من history مباشرة
      if (history['note'] != null &&
          history['note'].toString().trim().isNotEmpty) {
        final note = history['note'].toString().trim();
        if (!notes.contains(note)) {
          notes.add(note);
        }
      }

      // استخراج note من new_snapshot
      if (history['new_snapshot'] != null) {
        final newSnapshot = history['new_snapshot'] as Map<String, dynamic>;
        if (newSnapshot['note'] != null &&
            newSnapshot['note'].toString().trim().isNotEmpty) {
          final note = newSnapshot['note'].toString().trim();
          // نضيف فقط إذا كانت مختلفة عن القديمة (إضافة جديدة)
          final oldSnapshot = history['old_snapshot'] as Map<String, dynamic>?;
          final oldNote = oldSnapshot?['note']?.toString().trim();

          if (note != oldNote && !notes.contains(note)) {
            notes.add(note);
          }
        }
      }
    }

    return notes;
  }
}
