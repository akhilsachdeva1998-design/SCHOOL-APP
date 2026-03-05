import 'package:cloud_firestore/cloud_firestore.dart';

class AnnouncementModel {
  final String id, title, body, category, targetClass, postedBy, postedByName;
  final DateTime createdAt;
  final List<String> attachments;
  final bool isPinned, isImportant;

  AnnouncementModel({
    required this.id, required this.title, required this.body,
    required this.category, required this.targetClass,
    required this.postedBy, required this.postedByName,
    required this.createdAt, required this.attachments,
    this.isPinned = false, this.isImportant = false,
  });

  factory AnnouncementModel.fromMap(Map<String, dynamic> m, String id) =>
      AnnouncementModel(
        id: id, title: m['title'] ?? '', body: m['body'] ?? '',
        category: m['category'] ?? 'General',
        targetClass: m['targetClass'] ?? 'All',
        postedBy: m['postedBy'] ?? '', postedByName: m['postedByName'] ?? '',
        createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        attachments: List<String>.from(m['attachments'] ?? []),
        isPinned: m['isPinned'] ?? false,
        isImportant: m['isImportant'] ?? false,
      );

  Map<String, dynamic> toMap() => {
    'title': title, 'body': body, 'category': category,
    'targetClass': targetClass, 'postedBy': postedBy,
    'postedByName': postedByName, 'createdAt': createdAt,
    'attachments': attachments, 'isPinned': isPinned,
    'isImportant': isImportant,
  };
}
