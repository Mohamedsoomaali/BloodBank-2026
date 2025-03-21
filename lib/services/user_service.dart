import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user.dart';

class UserService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Register new user
  Future<void> registerUser(AppUser user, String password) async {
    UserCredential credential = await _auth.createUserWithEmailAndPassword(
      email: user.email,
      password: password,
    );

    String userId = credential.user!.uid;
    await _firestore.collection('users').doc(userId).set(user.toMap());
  }

  // Get current user profile
  Future<AppUser?> getCurrentUserProfile() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return null;

    DocumentSnapshot doc = await _firestore.collection('users').doc(currentUser.uid).get();

    if (!doc.exists) return null;

    return AppUser.fromFirestore(doc.data() as Map<String, dynamic>, doc.id);
  }

  // Update profile
  Future<void> updateUserProfile(AppUser updatedUser) async {
    await _firestore.collection('users').doc(updatedUser.id).update(updatedUser.toMap());
  }

  // Change password
  Future<void> changePassword(String newPassword) async {
    final user = _auth.currentUser;
    if (user != null) {
      await user.updatePassword(newPassword);
    }
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
  }
}
