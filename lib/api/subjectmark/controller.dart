import 'dart:developer' as developer;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:nextstep/api/subjectmark/model.dart';

class SubjectMarkController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Collection reference
  final String _collectionName = 'subjectMarks';

  // Get a document reference for a specific user ID
  DocumentReference<Map<String, dynamic>> _getUserDocRef(String userId) {
    return _firestore.collection(_collectionName).doc(userId);
  }

  // Get the current user's ID
  String get _currentUserId {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');
    return user.uid;
  }

  /// Add or update subject marks for a specific user
  /// Only one document per user will be maintained
  Future<void> setSubjectMarksForUser(String userId, List<SubjectMark> subjectMarks) async {
    try {
      final data = {
        'subjects': subjectMarks.map((mark) => _subjectMarkToMap(mark)).toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await _getUserDocRef(userId).set(data, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to update subject marks: $e');
    }
  }

  /// Add or update subject marks for the current user
  Future<void> setSubjectMarks(List<SubjectMark> subjectMarks) async {
    return setSubjectMarksForUser(_auth.currentUser!.uid, subjectMarks);
  }

  /// Get all subject marks for a specific user
  Future<List<SubjectMark>> getSubjectMarksForUser(String userId) async {
    try {
      final doc = await _getUserDocRef(userId).get(const GetOptions(source: Source.serverAndCache));

      if (!doc.exists) return [];

      final data = doc.data();
      if (data == null || data['subjects'] == null) return [];

      try {
        final subjects = data['subjects'] as List?;
        if (subjects == null) return [];

        return subjects
            .whereType<Map<String, dynamic>>()
            .map(_mapToSubjectMark)
            .toList();
      } catch (e) {
        developer.log('Error parsing subject marks', error: e);
        return [];
      }
    } catch (e) {
      if (e is FirebaseException && e.code == 'not-found') {
        return [];
      }
      developer.log('Error getting subject marks', error: e);
      rethrow;
    }
  }

  /// Get all subject marks for the current user
  Future<List<SubjectMark>> getSubjectMarks() async {
    return getSubjectMarksForUser(_auth.currentUser!.uid);
  }

  /// Add a single subject mark for a specific user
  Future<void> addSubjectMarkForUser(String userId, SubjectMark mark) async {
    try {
      await _getUserDocRef(userId).set({
        'subjects': FieldValue.arrayUnion([_subjectMarkToMap(mark)]),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to add subject mark: $e');
    }
  }

  /// Add a single subject mark for the current user
  Future<void> addSubjectMark(SubjectMark mark) async {
    return addSubjectMarkForUser(_auth.currentUser!.uid, mark);
  }

  /// Update an existing subject mark for a specific user
  Future<void> updateSubjectMarkForUser(String userId, SubjectMark oldMark, SubjectMark newMark) async {
    try {
      final docRef = _getUserDocRef(userId);

      // Remove old mark if exists
      await docRef.set({
        'subjects': FieldValue.arrayRemove([_subjectMarkToMap(oldMark)]),
      }, SetOptions(merge: true));

      // Add new mark
      await docRef.set({
        'subjects': FieldValue.arrayUnion([_subjectMarkToMap(newMark)]),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to update subject mark: $e');
    }
  }

  /// Update an existing subject mark for the current user
  Future<void> updateSubjectMark(SubjectMark oldMark, SubjectMark newMark) async {
    return updateSubjectMarkForUser(_auth.currentUser!.uid, oldMark, newMark);
  }

  /// Remove a subject mark for a specific user
  Future<void> removeSubjectMarkForUser(String userId, SubjectMark mark) async {
    try {
      await _getUserDocRef(userId).set({
        'subjects': FieldValue.arrayRemove([_subjectMarkToMap(mark)]),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to remove subject mark: $e');
    }
  }

  /// Remove a subject mark for the current user
  Future<void> removeSubjectMark(SubjectMark mark) async {
    return removeSubjectMarkForUser(_auth.currentUser!.uid, mark);
  }

  /// Get a stream of subject marks for a specific user for real-time updates
  Stream<List<SubjectMark>> getSubjectMarksStreamForUser(String userId) {
    return _getUserDocRef(userId).snapshots().map<List<SubjectMark>>((doc) {
      if (!doc.exists) return [];

      final data = doc.data();
      if (data == null || data['subjects'] == null) return [];

      return (data['subjects'] as List)
          .map<SubjectMark>((item) => _mapToSubjectMark(item as Map<String, dynamic>))
          .toList();
    }).handleError((e) {
      throw Exception('Failed to stream subject marks: $e');
    });
  }

  /// Get a stream of subject marks for the current user
  Stream<List<SubjectMark>> getSubjectMarksStream() {
    return getSubjectMarksStreamForUser(_currentUserId);
  }

  // Helper method to convert SubjectMark to Map
  Map<String, dynamic> _subjectMarkToMap(SubjectMark mark) {
    return {
      'name': mark.name,
      'mark': mark.mark,
      'uid': mark.uid,
    };
  }

  // Helper method to convert Map to SubjectMark
  SubjectMark _mapToSubjectMark(Map<String, dynamic> map) {
    return SubjectMark(
      name: map['name'] as String,
      mark: map['mark'] as int,
      uid: map['uid'] as String,
    );
  }
}
