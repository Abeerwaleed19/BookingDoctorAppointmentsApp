import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../model/doctor_model.dart';
import '../model/review_model.dart';
import '../utills/snackbar_service.dart';
import 'user_service.dart';

class DoctorService {
  static final _db = FirebaseFirestore.instance;

  static Stream<List<DoctorModel>> doctors() {
    return _db
        .collection("doctors")
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => DoctorModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  static Stream<List<DoctorModel>> doctorsByHospital(String hospitalId) {
    return FirebaseFirestore.instance
        .collection('doctors')
        .where('hospitalId', isEqualTo: hospitalId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => DoctorModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  static Future<DoctorModel?> getDoctor(String id) async {
    final doc = await _db.collection("doctors").doc(id).get();
    if (!doc.exists) return null;
    return DoctorModel.fromMap(doc.id, doc.data()!);
  }

  static Stream<List<ReviewModel>> reviews(String doctorId) {
    return _db
        .collection("doctors")
        .doc(doctorId)
        .collection("reviews")
        .orderBy("createdAt", descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ReviewModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  static Future<bool> addReview({
    required String doctorId,
    required String bookingId,
    required double rating,
    required String comment,
  }) async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;

      if (uid == null) {
        BotToastService.showErrorMessage("Please login first");
        return false;
      }

      if (rating < 1 || rating > 5) {
        BotToastService.showErrorMessage("Invalid rating");
        return false;
      }

      final profile = await UserService.getProfile();

      if (profile == null) {
        BotToastService.showErrorMessage("Please complete your profile");
        return false;
      }

      final bookingRef = _db.collection("bookings").doc(bookingId);

      final doctorRef = _db.collection("doctors").doc(doctorId);

      final reviewRef = doctorRef.collection("reviews").doc(bookingId);

      final added = await _db.runTransaction<bool>((tx) async {
        final bookingDoc = await tx.get(bookingRef);

        if (!bookingDoc.exists) {
          throw Exception("Booking not found");
        }

        final bookingData = bookingDoc.data()!;

        if (bookingData['userId'] != uid) {
          throw Exception("You are not allowed to review this booking");
        }

        if (bookingData['doctorId'] != doctorId) {
          throw Exception("Invalid doctor for this booking");
        }

        if (bookingData['status'] != 'completed') {
          throw Exception("Only completed bookings can be reviewed");
        }

        final existingReview = await tx.get(reviewRef);

        if (existingReview.exists) {
          return false;
        }

        final doctorDoc = await tx.get(doctorRef);

        if (!doctorDoc.exists) {
          throw Exception("Doctor not found");
        }

        final data = doctorDoc.data()!;

        final count = (data['reviewsCount'] ?? 0).toInt();
        final oldRating = (data['rating'] ?? 0).toDouble();

        final newRating = ((oldRating * count) + rating) / (count + 1);

        tx.set(reviewRef, {
          "bookingId": bookingId,
          "userId": uid,
          "userName": profile['nickname'] ?? profile['name'] ?? 'User',
          "rating": rating,
          "comment": comment,
          "createdAt": FieldValue.serverTimestamp(),
        });

        tx.update(doctorRef, {
          "rating": double.parse(newRating.toStringAsFixed(1)),
          "reviewsCount": count + 1,
        });

        return true;
      });

      if (!added) {
        BotToastService.showErrorMessage(
          "You have already reviewed this booking",
        );
        return false;
      }

      return true;
    } on FirebaseException catch (e) {
      BotToastService.showErrorMessage(e.message ?? "Failed to add review");
      return false;
    } catch (e) {
      BotToastService.showErrorMessage(
        e.toString().replaceFirst("Exception: ", ""),
      );
      return false;
    }
  }

  static Future<bool> hasReviewed({
    required String doctorId,
    required String bookingId,
  }) async {
    final review = await _db
        .collection("doctors")
        .doc(doctorId)
        .collection("reviews")
        .doc(bookingId)
        .get();

    return review.exists;
  }
}
