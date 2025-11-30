class Complaint {
  final String id;
  final String title;
  final String citizenName;
  final String department;
   String status; 
  final String description;
  final DateTime createdAt;
   final List<String> attachments;
 
  final List<Map<String, dynamic>> histories;

  Complaint({
    required this.id,
    required this.title,
    required this.citizenName,
    required this.department,
    required this.status,
    required this.description,
    required this.createdAt,
    required this.attachments,
    this.histories = const [],
  });
  
  Complaint copyWith({
  String? status,
  List<String>? attachments,
  List<Map<String, dynamic>>? histories,
}) {
  return Complaint(
    id: id,
    title: title,
    citizenName: citizenName,
    department: department,
    status: status ?? this.status,
    description: description,
    createdAt: createdAt,
    attachments: attachments ?? this.attachments,
    histories: histories ?? this.histories,
  );
}
}



