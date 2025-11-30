import 'package:equatable/equatable.dart';
import '../../complaint_detail/data/models/complaint.dart';

abstract class ComplaintsListState extends Equatable {
  const ComplaintsListState();

  @override
  List<Object?> get props => [];
}

class ComplaintsListInitial extends ComplaintsListState {
  const ComplaintsListInitial();
}

class ComplaintsListLoading extends ComplaintsListState {
  const ComplaintsListLoading();
}

class ComplaintsListLoaded extends ComplaintsListState {
  final List<Complaint> complaints;

  const ComplaintsListLoaded(this.complaints);

  @override
  List<Object?> get props => [complaints];
}

class ComplaintsListError extends ComplaintsListState {
  final String message;

  const ComplaintsListError(this.message);

  @override
  List<Object?> get props => [message];
}
