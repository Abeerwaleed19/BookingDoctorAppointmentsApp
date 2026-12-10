import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/hospital_model.dart';

class HospitalService {
  static Stream<List<HospitalModel>> hospitals() {
    return FirebaseFirestore.instance
        .collection("hospitals")
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => HospitalModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }
}
