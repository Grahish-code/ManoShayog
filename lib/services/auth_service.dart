//
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
//
// class AuthService {
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//
//   // Get current user
//   User? get currentUser => _auth.currentUser;
//
//   // Auth state stream
//   Stream<User?> get authStateChanges => _auth.authStateChanges();
//
//   // Sign in
//   Future<UserCredential> signInWithEmail(String email, String password) async {
//     return await _auth.signInWithEmailAndPassword(email: email, password: password);
//   }
//
//   // Sign up
//   Future<UserCredential> signUpWithEmail(String email, String password, String name) async {
//     try {
//       print('📝 Creating Firebase user...');
//       final userCredential = await _auth.createUserWithEmailAndPassword(
//         email: email,
//         password: password,
//       );
//
//       print('✅ Firebase user created: ${userCredential.user?.uid}');
//
//       print('📝 Updating display name...');
//       await userCredential.user?.updateDisplayName(name);
//
//       print('📝 Creating Firestore document...');
//       // ✅ CREATE FIRESTORE DOCUMENT
//       await _firestore
//           .collection('users')
//           .doc(userCredential.user!.uid)
//           .set({
//         'name': name,
//         'email': email,
//         'createdAt': FieldValue.serverTimestamp(),
//         'profileCompleted': false,
//         'userType': 'patient', // Default to patient
//         'uid': userCredential.user!.uid,
//       });
//
//       print('✅ Firestore document created successfully!');
//
//       return userCredential;
//     } catch (e) {
//       print('❌ Sign up error: $e');
//       throw e;
//     }
//   }
//
//   // Sign out
//   Future<void> signOut() async {
//     await _auth.signOut();
//   }
// }
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth state stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign in
  Future<UserCredential> signInWithEmail(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  // Sign up
  Future<UserCredential> signUpWithEmail(String email, String password, String name) async {
    try {
      print('📝 Creating Firebase user...');
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      print('✅ Firebase user created: ${userCredential.user?.uid}');

      print('📝 Updating display name...');
      await userCredential.user?.updateDisplayName(name);

      print('📝 Creating Firestore document...');
      // ✅ CREATE FIRESTORE DOCUMENT
      await _firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .set({
        'name': name,
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
        'profileCompleted': false,
        'userType': 'patient', // Default to patient
        'uid': userCredential.user!.uid,
      });

      print('✅ Firestore document created successfully!');

      return userCredential;
    } catch (e) {
      print('❌ Sign up error: $e');
      throw e;
    }
  }

  // Sign out with cache clearing
  Future<void> signOut() async {
    try {
      print('🔄 Starting sign out process...');

      // 1. Clear all SharedPreferences cache
      print('🗑️ Clearing SharedPreferences cache...');
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      print('✅ SharedPreferences cleared');

      // 2. Sign out from Firebase Auth
      print('🔓 Signing out from Firebase Auth...');
      await _auth.signOut();
      print('✅ Firebase Auth sign out complete');

      print('✅ Sign out process completed successfully!');
    } catch (e) {
      print('❌ Error during sign out: $e');
      // Still try to sign out even if cache clearing fails
      await _auth.signOut();
      throw e;
    }
  }

  // Optional: Clear cache without signing out (useful for refresh)
  Future<void> clearCacheOnly() async {
    try {
      print('🗑️ Clearing cache only...');
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      print('✅ Cache cleared successfully');
    } catch (e) {
      print('❌ Error clearing cache: $e');
      throw e;
    }
  }

  // Optional: Clear specific cache keys
  Future<void> clearUserDataCache() async {
    try {
      print('🗑️ Clearing user data cache...');
      final prefs = await SharedPreferences.getInstance();

      // Remove specific keys used by UserDataNotifier
      await prefs.remove('complete_user_data');
      await prefs.remove('last_user_sync');

      print('✅ User data cache cleared');
    } catch (e) {
      print('❌ Error clearing user data cache: $e');
      throw e;
    }
  }
}