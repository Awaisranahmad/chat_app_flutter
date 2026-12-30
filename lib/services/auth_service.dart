import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? getCurrentUser() {
    return _auth.currentUser;
  }

  Future<User?> signUp(String email, String password, String name) async {
    try {
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'name': name,
        'email': email,
        'uid': userCredential.user!.uid,
        'isOnline': true,
        'lastSeen': DateTime.now(),
        'createdAt': DateTime.now(),
      });

      return userCredential.user;
    } on FirebaseAuthException {
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<User?> login(String email, String password) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      try {
        await _firestore
            .collection('users')
            .doc(userCredential.user!.uid)
            .update({'isOnline': true, 'lastSeen': DateTime.now()});
      } catch (_) {
        // Presence is best-effort: a Firestore hiccup (or a missing user
        // document) must not turn a successful login into a failure.
      }
      return userCredential.user;
    } on FirebaseAuthException {
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> logout() async {
    User? user = _auth.currentUser;
    if (user != null) {
      try {
        await _firestore.collection('users').doc(user.uid).update({
          'isOnline': false,
          'lastSeen': DateTime.now(),
        });
      } catch (_) {
        // Presence is best-effort: never let it block signing out.
      }
    }
    await _auth.signOut();
  }
}
