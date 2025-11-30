import '../../../services/api_service.dart';
import '../../complaint_detail/data/models/complaint.dart';

class ComplaintsRepository {

  Future<List<Complaint>> getAllComplaints({String? employeeId}) async {
    try {
      return await ApiService.getAllComplaints(employeeId: employeeId);
    } catch (e) {
      
      rethrow;
    }
  }

 
  Future<Complaint> updateComplaintStatus({
    required String complaintId,
    required String newStatus,
    String? note,
  }) async {
    try {
      return await ApiService.updateComplaintStatus(
        complaintId: complaintId,
        newStatus: newStatus,
        note: note,
      );
    } catch (e) {
      rethrow;
    }
  }
}
