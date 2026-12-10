import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utills/snackbar_service.dart';

class UserService {
  static String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  static DocumentReference<Map<String, dynamic>> _userRef(String uid) {
    return FirebaseFirestore.instance.collection("users").doc(uid);
  }

  static Stream<Map<String, dynamic>?> profileStream() {
    final uid = _uid;
    if (uid == null) return Stream.value(null);
    return _userRef(uid).snapshots().map((doc) => doc.data());
  }

  static Future<Map<String, dynamic>?> getProfile() async {
    final uid = _uid;
    if (uid == null) return null;
    final doc = await _userRef(uid).get();
    return doc.data();
  }

  static Future<bool> isProfileCompleted() async {
    final data = await getProfile();
    return data?['profileCompleted'] == true;
  }

  static Future<bool> saveProfile({
    required String nickname,
    required String email,
    required String dateOfBirth,
    required String gender,
    String? fullName,
    String? city,
    File? image,
  }) async {
    final uid = _uid;
    if (uid == null) return false;

    try {
      String? imageBase64;
      if (image != null) {
        final bytes = await image.readAsBytes();
        imageBase64 = base64Encode(bytes);
      }

      final data = <String, dynamic>{
        "nickname": nickname,
        "email": email,
        "dateOfBirth": dateOfBirth,
        "gender": gender,
        "profileCompleted": true,
      };
      if (fullName != null && fullName.isNotEmpty) data["name"] = fullName;
      if (city != null && city.isNotEmpty) data["city"] = city;
      if (imageBase64 != null) data["image"] = imageBase64;

      await _userRef(uid).set(data, SetOptions(merge: true));
      return true;
    } on FirebaseException catch (e) {
      BotToastService.showErrorMessage(e.message ?? "Failed to save profile");
      return false;
    } catch (e) {
      BotToastService.showErrorMessage("Something Went Wrong.");
      return false;
    }
  }
}
