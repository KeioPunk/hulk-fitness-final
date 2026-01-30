import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Future<User?> signInOrSignUp(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email, 
        password: password
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
        try {
          UserCredential result = await _auth.createUserWithEmailAndPassword(
            email: email, 
            password: password
          );
          return result.user;
        } catch (e) {
          return null;
        }
      }
      return null;
    }
  }

  Future<void> addWorkout(String name) async {
    if (currentUser != null) {
      await _db.collection('workouts').add({
        'name': name,
        'userId': currentUser!.uid,
        'timestamp': FieldValue.serverTimestamp(),
      });
    }
  }

  Stream<QuerySnapshot> getWorkouts() {
    return _db.collection('workouts')
        .where('userId', isEqualTo: currentUser?.uid)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}