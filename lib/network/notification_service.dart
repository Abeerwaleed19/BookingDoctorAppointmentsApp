import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../model/notification_model.dart';

class NotificationService {
  static String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  static CollectionReference<Map<String, dynamic>>? get _ref {
    final uid = _uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .collection("notifications");
  }

  static Stream<List<NotificationModel>> notifications() {
    final ref = _ref;
    if (ref == null) return Stream.value([]);
    return ref
        .orderBy("createdAt", descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => NotificationModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  static Stream<int> unreadCount() {
    final ref = _ref;
    if (ref == null) return Stream.value(0);
    return ref
        .where("isRead", isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  static Future<void> add({
    required String type,
    required String title,
    required String body,
  }) async {
    final ref = _ref;
    if (ref == null) return;

    try {
      await ref.add({
        "title": title,
        "body": body,
        "type": type,
        "isRead": false,
        "createdAt": FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print("NOTIFICATION ERROR: $e");
    }
  }

  static Future<void> markAsRead(String id) async {
    await _ref?.doc(id).update({"isRead": true});
  }

  static Future<void> markAllAsRead() async {
    final ref = _ref;
    if (ref == null) return;
    final unread = await ref.where("isRead", isEqualTo: false).get();
    final batch = FirebaseFirestore.instance.batch();
    for (final doc in unread.docs) {
      batch.update(doc.reference, {"isRead": true});
    }
    await batch.commit();
  }
}
