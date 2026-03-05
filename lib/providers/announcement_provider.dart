import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/announcement_model.dart';
import '../utils/app_constants.dart';

class AnnouncementProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<AnnouncementModel>> streamAnnouncements({String? classFilter}) {
    return _db
        .collection(AppConstants.colAnnouncements)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => AnnouncementModel.fromMap(d.data(), d.id))
            .where((a) =>
                classFilter == null ||
                a.targetClass == 'All' ||
                a.targetClass == classFilter)
            .toList());
  }

  Future<bool> postAnnouncement(AnnouncementModel a) async {
    try {
      await _db.collection(AppConstants.colAnnouncements).add(a.toMap());
      return true;
    } catch (_) { return false; }
  }

  Future<bool> deleteAnnouncement(String id) async {
    try {
      await _db.collection(AppConstants.colAnnouncements).doc(id).delete();
      return true;
    } catch (_) { return false; }
  }

  Future<bool> togglePin(String id, bool current) async {
    try {
      await _db.collection(AppConstants.colAnnouncements)
          .doc(id).update({'isPinned': !current});
      return true;
    } catch (_) { return false; }
  }
}
