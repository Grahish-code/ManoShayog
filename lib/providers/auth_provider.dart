import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart'; // ADD THIS IMPORT
// Auth service provider
final authServiceProvider = Provider<AuthService>((ref) => AuthService());

// Current user stream
final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

// Profile completion check
final isProfileCompleteProvider = FutureProvider.family<bool, String>((ref, uid) async {
  try {
    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    if (!doc.exists) return false;
    final data = doc.data()!;
    return data.containsKey('gender') &&
        data.containsKey('dateOfBirth') &&
        data.containsKey('userType');
  } catch (e) {
    return false;
  }
});
