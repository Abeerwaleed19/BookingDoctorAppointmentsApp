import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../model/doctor_model.dart';
import '../model/hospital_model.dart';
import '../utills/snackbar_service.dart';

class FavoriteService {
  static String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  static CollectionReference<Map<String, dynamic>>? get _ref {
    final uid = _uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .collection("favorites");
  }

  static String doctorKey(String id) => "doctor_$id";
  static String hospitalKey(String id) => "hospital_$id";

  static Stream<Set<String>> keys() {
    final ref = _ref;
    if (ref == null) return Stream.value({});
    return ref.snapshots().map((s) => s.docs.map((d) => d.id).toSet());
  }

  static Stream<List<DoctorModel>> doctors() {
    final ref = _ref;
    if (ref == null) return Stream.value([]);
    return ref
        .where("type", isEqualTo: "doctor")
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) =>
                    DoctorModel.fromMap(doc.data()["doctorId"], doc.data()),
              )
              .toList(),
        );
  }

  static Stream<List<HospitalModel>> hospitals() {
    final ref = _ref;
    if (ref == null) return Stream.value([]);
    return ref
        .where("type", isEqualTo: "hospital")
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) =>
                    HospitalModel.fromMap(doc.data()["hospitalId"], doc.data()),
              )
              .toList(),
        );
  }

  static Future<void> _toggle(
    String key,
    Map<String, dynamic> data,
    bool isFav,
  ) async {
    try {
      final ref = _ref;

      if (ref == null) {
        BotToastService.showErrorMessage("Please login first");
        return;
      }

      final doc = ref.doc(key);

      if (isFav) {
        await doc.delete();
      } else {
        await doc.set(data);
      }
    } on FirebaseException catch (e) {
      BotToastService.showErrorMessage(e.message ?? 'Failed');
    } catch (e) {
      BotToastService.showErrorMessage("Something Went Wrong.");
    }
  }

  static Future<void> toggleDoctor(DoctorModel doctor, bool isFav) => _toggle(
    doctorKey(doctor.id),
    {...doctor.toMap(), 'type': 'doctor', 'doctorId': doctor.id},
    isFav,
  );

  static Future<void> toggleHospital(HospitalModel hospital, bool isFav) =>
      _toggle(hospitalKey(hospital.id), {
        ...hospital.toMap(),
        'type': 'hospital',
        'hospitalId': hospital.id,
      }, isFav);
}
