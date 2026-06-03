import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chalo_chaly/models/user_model.dart';
import 'package:flutter/foundation.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Generic method to set a document
  Future<void> setDocument(String collection, String docId, Map<String, dynamic> data) async {
    try {
      await _db.collection(collection).doc(docId).set(data, SetOptions(merge: true))
          .timeout(const Duration(seconds: 10), onTimeout: () {
        debugPrint('Firestore timeout: $collection/$docId');
        throw TimeoutException('Firestore write timeout');
      });
    } catch (e) {
      debugPrint('Firestore error: failed to set document in $collection: $e');
      rethrow; // Propagate error so calling code can handle it
    }
  }

  // Generic method to get a document
  Future<Map<String, dynamic>?> getDocument(String collection, String docId) async {
    try {
      final doc = await _db.collection(collection).doc(docId).get()
          .timeout(const Duration(seconds: 10), onTimeout: () {
        debugPrint('Firestore timeout: $collection/$docId');
        throw TimeoutException('Firestore read timeout');
      });
      return doc.data();
    } catch (e) {
      debugPrint('Firestore error: failed to get document in $collection: $e');
      return null;
    }
  }

  // Generic method to delete a document
  Future<void> deleteDocument(String collection, String docId) async {
    try {
      await _db.collection(collection).doc(docId).delete();
    } catch (e) {
      debugPrint('Firestore error: failed to delete document in $collection: $e');
    }
  }

  // Save/Update user profile helper
  Future<void> saveUser(User user) async {
    if (user.id == null) return;
    await setDocument('users', user.id!, user.toJson());
  }

  // Get user profile helper
  Future<User?> getUser(String id) async {
    final data = await getDocument('users', id);
    if (data == null) return null;
    return User.fromJson(data);
  }

  // Real-time synchronization stream of collection updates
  Stream<QuerySnapshot> streamCollection(String collection) {
    return _db.collection(collection).snapshots();
  }

  // Sync whole table helper (for offline sync when connection is established)
  Future<void> syncTable(String collection, List<Map<String, dynamic>> localItems, String idField) async {
    final batch = _db.batch();
    for (var item in localItems) {
      final docId = item[idField]?.toString();
      if (docId != null) {
        final docRef = _db.collection(collection).doc(docId);
        batch.set(docRef, item, SetOptions(merge: true));
      }
    }
    await batch.commit();
  }
}
