class TimelineEntry {
  final String action;
  final DateTime dateTime;
  final String? note;
  final String? actor;
  final String eventType;
 
  final Map<String, dynamic>? oldSnapshot;
  final Map<String, dynamic>? newSnapshot;
  final Map<String, dynamic>? userDetails;
  final List<String>? changes;

  TimelineEntry({
    required this.action,
    required this.dateTime,
    required this.eventType,
    this.note,
    this.actor,
    this.oldSnapshot,
    this.newSnapshot,
    this.userDetails,
    this.changes,
  });
}
