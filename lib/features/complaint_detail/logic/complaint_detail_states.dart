import '../data/models/complaint.dart';
import '../data/models/timeline_entry.dart';

abstract class ComplaintDetailState {}

class ComplaintDetailInitial extends ComplaintDetailState {}

class ComplaintDetailLoading extends ComplaintDetailState {}

class ComplaintDetailError extends ComplaintDetailState {
  final String message;
  ComplaintDetailError(this.message);
}

class ComplaintDetailLoaded extends ComplaintDetailState {
  final Complaint complaint;
  final List<TimelineEntry> timeline;
  final List<String> internalNotes;

  ComplaintDetailLoaded({
    required this.complaint,
    required this.timeline,
    required this.internalNotes,
  });

  ComplaintDetailLoaded copyWith({
    Complaint? complaint,
    List<TimelineEntry>? timeline,
    List<String>? internalNotes,
  }) {
    return ComplaintDetailLoaded(
      complaint: complaint ?? this.complaint,
      timeline: timeline ?? this.timeline,
      internalNotes: internalNotes ?? this.internalNotes,
    );
  }
}
