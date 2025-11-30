import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:governmentcomplaint/features/complaint_detail/data/repository/complaint_repository.dart';
import 'package:governmentcomplaint/utils/status_helper.dart';
import '../data/models/complaint.dart';
import '../data/models/timeline_entry.dart';
import 'complaint_detail_states.dart';

class ComplaintDetailCubit extends Cubit<ComplaintDetailState> {
  final ComplaintRepository repository;

  ComplaintDetailCubit(this.repository) : super(ComplaintDetailInitial());

  Future<void> loadComplaintDetails(String id,
      {Complaint? existingComplaint}) async {
    emit(ComplaintDetailLoading());
    try {
      // قفل الشكوى عند فتحها
      try {
        await repository.lockComplaint(id);
      } catch (e) {
        // لا نوقف التحميل إذا فشل القفل، فقط نسجل الخطأ
        print('فشل في قفل الشكوى: $e');
      }

      final complaint = await repository.fetchComplaintById(id,
          existingComplaint: existingComplaint);
      final timeline = repository.buildTimelineForComplaint(complaint);

      // استخراج الملاحظات الداخلية من histories
      final internalNotes =
          repository.extractInternalNotesFromHistories(complaint);

      emit(ComplaintDetailLoaded(
        complaint: complaint,
        timeline: timeline,
        internalNotes: internalNotes,
      ));
    } catch (e) {
      emit(ComplaintDetailError('فشل تحميل البيانات: $e'));
    }
  }

  /// إلغاء قفل الشكوى عند إغلاق الشاشة
  Future<void> unlockComplaint(String complaintId) async {
    try {
      await repository.unlockComplaint(complaintId);
    } catch (e) {
      // لا نرمي الخطأ، فقط نسجله
      print('فشل في إلغاء قفل الشكوى: $e');
    }
  }

  Future<void> changeStatus(String complaintId, String newStatus,
      {String? note}) async {
    if (state is ComplaintDetailLoaded) {
      final current = state as ComplaintDetailLoaded;

      // إظهار حالة التحميل
      emit(ComplaintDetailLoading());

      try {
        // تحديث الحالة عبر API
        final updatedComplaint = await repository.updateComplaintStatus(
          complaintId: complaintId,
          newStatus: newStatus,
          note: note,
        );

        // بناء timeline جديد مع الإضافة الجديدة
        final updatedTimeline = [
          ...current.timeline,
          TimelineEntry(
            action: StatusHelper.getActionMessage(newStatus),
            dateTime: DateTime.now(),
            actor: 'الموظف الحكومي',
            note: note,
            eventType: 'status_changed',
          )
        ];

        // إعادة بناء timeline من histories الجديدة إذا كانت موجودة
        final finalTimeline = updatedComplaint.histories.isNotEmpty
            ? repository.buildTimelineForComplaint(updatedComplaint)
            : updatedTimeline;

        emit(ComplaintDetailLoaded(
          complaint: updatedComplaint,
          timeline: finalTimeline,
          internalNotes: current.internalNotes,
        ));
      } catch (e) {
        // في حالة الخطأ، نعيد الحالة السابقة
        emit(current);
        // نرمي الخطأ مرة أخرى ليتم التعامل معه في UI
        rethrow;
      }
    }
  }

  /// إضافة ملاحظة للشكوى وحفظها في API وسجل الإجراءات
  Future<void> addNote(String note) async {
    if (state is ComplaintDetailLoaded) {
      final current = state as ComplaintDetailLoaded;

      // إظهار حالة التحميل
      emit(ComplaintDetailLoading());

      try {
        // إضافة الملاحظة عبر API (ستُحفظ في histories)
        await repository.addNoteToComplaint(
          complaintId: current.complaint.id,
          note: note,
          currentStatus: current.complaint.status,
        );

        // إعادة تحميل الشكوى بالكامل من API لضمان الحصول على أحدث البيانات
        final updatedComplaint = await repository.fetchComplaintById(
          current.complaint.id,
        );

        // إعادة بناء timeline من histories الجديدة
        final updatedTimeline =
            repository.buildTimelineForComplaint(updatedComplaint);

        // استخراج الملاحظات الداخلية من histories (بما في ذلك الجديدة)
        final updatedNotes =
            repository.extractInternalNotesFromHistories(updatedComplaint);

        emit(ComplaintDetailLoaded(
          complaint: updatedComplaint,
          timeline: updatedTimeline,
          internalNotes: updatedNotes,
        ));
      } catch (e) {
        // في حالة الخطأ، نعيد الحالة السابقة
        emit(current);
        // نرمي الخطأ مرة أخرى ليتم التعامل معه في UI
        rethrow;
      }
    }
  }
}
