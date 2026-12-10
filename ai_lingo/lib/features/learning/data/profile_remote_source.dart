import 'package:ai_lingo/features/learning/models/setup_profile.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class ProfileRemoteSource {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> doc(String uid) =>
      firestore.collection('users').doc(uid);

  Future<SetupProfile?> fetch(String uid) async {
    try {
      final snapshot = await doc(
        uid,
      ).get().timeout(const Duration(seconds: 8));
      final data = snapshot.data()?['profile'];
      if (data is! Map) return null;
      return SetupProfile.fromJSON(Map<String, dynamic>.from(data));
    } catch (e) {
      debugPrint('Profile fetch failed: $e');
      return null;
    }
  }

  Future<void> save(String uid, SetupProfile profile) async {
    try {
      await doc(uid).set({
        'profile': profile.toJSON(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Profile save failed: $e');
    }
  }
}
