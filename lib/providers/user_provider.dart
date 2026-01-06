import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

final userProvider = StateNotifierProvider<UserNotifier, UserModel?>((ref) {
  return UserNotifier();
});

class UserNotifier extends StateNotifier<UserModel?> {
  UserNotifier() : super(null);

  final CollectionReference users =
      FirebaseFirestore.instance.collection('users');

  Future<void> fetchUserRole(String uid) async {
    final doc = await users.doc(uid).get();
    if (doc.exists) {
      state = UserModel.fromMap(doc.data() as Map<String, dynamic>, uid);
    }
  }

  Future<void> createUser(String uid, String email, String role) async {
    await users.doc(uid).set({
      'email': email,
      'role': role,
    });
  }
}
