import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '/models/user.dart';

class UserProvider extends ChangeNotifier {
  AppUser? _user;

  AppUser? get user => _user;

  Future<void> fetchUserData() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(currentUser.uid)
        .get();

    if (doc.exists) {
      _user = AppUser.fromMap(doc.data()!, currentUser.uid);
      notifyListeners();
    }
  }

  Future<void> updateUser(AppUser updatedUser) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(updatedUser.uid)
        .update(updatedUser.toMap());

    _user = updatedUser;
    notifyListeners();
  }
}
