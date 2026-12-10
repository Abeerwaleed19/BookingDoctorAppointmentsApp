import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../utills/snackbar_service.dart';

class FirebaseAuthService {
  static Future<bool> createAccount(
    String email,
    String password,
    String name,
  ) async {
    try {
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);
      await credential.user!.updateDisplayName(name);

      await FirebaseFirestore.instance
          .collection("users")
          .doc(credential.user!.uid)
          .set({
            "name": name,
            "email": email,
            "createdAt": FieldValue.serverTimestamp(),
          });

      return true;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        BotToastService.showErrorMessage("The password provided is too weak.");
      } else if (e.code == 'email-already-in-use') {
        BotToastService.showErrorMessage(
          'The account already exists for that email.',
        );
      } else if (e.code == 'invalid-email') {
        BotToastService.showErrorMessage('The email address is not valid.');
      } else {
        BotToastService.showErrorMessage(e.message ?? 'Something Went Wrong.');
      }
      return false;
    } catch (e) {
      BotToastService.showErrorMessage('Something Went Wrong.');
      return false;
    }
  }

  static Future<bool> login(String email, String password) async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return true;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        BotToastService.showErrorMessage('No user found for that email.');
      } else if (e.code == 'invalid-credential' || e.code == 'wrong-password') {
        BotToastService.showErrorMessage('Email or password is incorrect');
      } else {
        BotToastService.showErrorMessage(e.message ?? 'Something Went Wrong..');
      }
      return false;
    } catch (e) {
      BotToastService.showErrorMessage('Something Went Wrong..');
      return false;
    }
  }

  static Future<UserCredential> signInWithGoogle() async {
    final GoogleSignInAccount result = await GoogleSignIn.instance
        .authenticate();

    final googleAuth = result.authentication;

    final credentials = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    final userCredential = await FirebaseAuth.instance.signInWithCredential(
      credentials,
    );

    final user = userCredential.user!;
    final googleEmail = result.email;

    final email = (user.email != null && user.email!.isNotEmpty)
        ? user.email!
        : googleEmail;

    if (userCredential.additionalUserInfo?.isNewUser ?? false) {
      await FirebaseFirestore.instance.collection("users").doc(user.uid).set({
        "name": user.displayName ?? result.displayName,
        "email": email,
        "createdAt": FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }

    return userCredential;
  }

  static Future<void> sendPasswordResetEmail(String email) async {
    await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
  }

  static Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
  }
}
