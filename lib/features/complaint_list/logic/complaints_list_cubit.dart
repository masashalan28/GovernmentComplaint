import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/complaints_repository.dart';
import 'complaints_list_states.dart';

class ComplaintsListCubit extends Cubit<ComplaintsListState> {
  final ComplaintsRepository _repository;

  ComplaintsListCubit({ComplaintsRepository? repository})
      : _repository = repository ?? ComplaintsRepository(),
        super(const ComplaintsListInitial());

  /// جلب جميع الشكاوى
  Future<void> fetchComplaints({String? employeeId}) async {
    emit(const ComplaintsListLoading());
    try {
      final complaints = await _repository.getAllComplaints(
        employeeId: employeeId,
      );
      emit(ComplaintsListLoaded(complaints));
    } catch (e) {
      emit(ComplaintsListError(e.toString()));
    }
  }

  /// تحديث حالة الشكوى
  Future<void> updateComplaintStatus({
    required String complaintId,
    required String newStatus,
    String? note,
  }) async {
    try {
      final updatedComplaint = await _repository.updateComplaintStatus(
        complaintId: complaintId,
        newStatus: newStatus,
        note: note,
      );

      if (state is ComplaintsListLoaded) {
        
        final currentState = state as ComplaintsListLoaded;
        final updatedComplaints = currentState.complaints.map((complaint) {
          if (complaint.id == complaintId || 
              complaint.id == updatedComplaint.id ||
              complaint.id == updatedComplaint.id.toString()) {
            return updatedComplaint;
          }
          return complaint;
        }).toList();
        emit(ComplaintsListLoaded(updatedComplaints));
      }
    } catch (e) {
      emit(ComplaintsListError(e.toString()));
    }
  }
}
