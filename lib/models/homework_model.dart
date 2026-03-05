import 'package:cloud_firestore/cloud_firestore.dart';

class HomeworkModel {
  final String id, subject, classSection, description, assignedBy, assignedByName;
  final DateTime assignedDate, dueDate;
  final List<String> attachments;

  HomeworkModel({
    required this.id, required this.subject, required this.classSection,
    required this.description, required this.assignedDate,
    required this.dueDate, required this.assignedBy,
    required this.assignedByName, required this.attachments,
  });

  factory HomeworkModel.fromMap(Map<String, dynamic> m, String id) =>
      HomeworkModel(
        id: id, subject: m['subject'] ?? '',
        classSection: m['classSection'] ?? '',
        description: m['description'] ?? '',
        assignedDate: (m['assignedDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
        dueDate: (m['dueDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
        assignedBy: m['assignedBy'] ?? '',
        assignedByName: m['assignedByName'] ?? '',
        attachments: List<String>.from(m['attachments'] ?? []),
      );

  Map<String, dynamic> toMap() => {
    'subject': subject, 'classSection': classSection,
    'description': description, 'assignedDate': assignedDate,
    'dueDate': dueDate, 'assignedBy': assignedBy,
    'assignedByName': assignedByName, 'attachments': attachments,
  };

  bool get isOverdue => DateTime.now().isAfter(dueDate);
  bool get isDueToday {
    final n = DateTime.now();
    return dueDate.year == n.year && dueDate.month == n.month && dueDate.day == n.day;
  }
}
