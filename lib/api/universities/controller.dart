import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:nextstep/api/universities/model.dart';

class UniversityController extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Collection references
  final String _universitiesCollection = 'universities';
  final String _usersCollection = 'users';
  
  /// Get a stream of all universities
  Stream<QuerySnapshot> getUniversitiesStream() {
    return _firestore
        .collection(_universitiesCollection)
        .orderBy('name')
        .snapshots();
  }
  
  /// Delete a university by ID
  Future<void> deleteUniversityById(String universityId) async {
    try {
      await _firestore
          .collection(_universitiesCollection)
          .doc(universityId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete university: $e');
    }
  }

  /// Creates a new university or updates existing one based on user's current status
  Future<String?> createOrUpdateUniversity(University university) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      // Check if user already has a university linked
      final userDoc = await _firestore
          .collection(_usersCollection)
          .doc(user.uid)
          .get();

      String? existingUniversityId;
      if (userDoc.exists) {
        existingUniversityId = userDoc.data()?['linkedUniversityId'];
      }

      if (existingUniversityId != null) {
        // Update existing university
        return await _updateUniversity(existingUniversityId, university);
      } else {
        // Create new university
        return await _createNewUniversity(university, user.uid);
      }
    } catch (e) {
      throw Exception('Failed to create/update university: $e');
    }
  }

  /// Creates a new university document
  Future<String> _createNewUniversity(University university, String userId) async {
    try {
      // Create university document
      final universityRef = await _firestore
          .collection(_universitiesCollection)
          .add(_universityToMap(university));

      // Link university to user
      await _firestore
          .collection(_usersCollection)
          .doc(userId)
          .set({
        'linkedUniversityId': universityRef.id,
        'linkedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      return universityRef.id;
    } catch (e) {
      throw Exception('Failed to create university: $e');
    }
  }

  /// Updates an existing university document
  Future<String> _updateUniversity(String universityId, University university) async {
    try {
      await _firestore
          .collection(_universitiesCollection)
          .doc(universityId)
          .update({
        ..._universityToMap(university),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return universityId;
    } catch (e) {
      throw Exception('Failed to update university: $e');
    }
  }

  /// Gets the university linked to the current user
  Future<University?> getUserLinkedUniversity() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;

      final userDoc = await _firestore
          .collection(_usersCollection)
          .doc(user.uid)
          .get();

      if (!userDoc.exists) return null;

      final linkedUniversityId = userDoc.data()?['linkedUniversityId'];
      if (linkedUniversityId == null) return null;

      final universityDoc = await _firestore
          .collection(_universitiesCollection)
          .doc(linkedUniversityId)
          .get();

      if (!universityDoc.exists) return null;

      return _mapToUniversity(universityDoc.data()!, universityDoc.id);
    } catch (e) {
      throw Exception('Failed to get linked university: $e');
    }
  }

  /// Checks if current user has a university linked
  Future<bool> hasLinkedUniversity() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      final userDoc = await _firestore
          .collection(_usersCollection)
          .doc(user.uid)
          .get();

      return userDoc.exists && userDoc.data()?['linkedUniversityId'] != null;
    } catch (e) {
      return false;
    }
  }

  /// Unlinks university from current user
  Future<void> unlinkUniversity() async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      await _firestore
          .collection(_usersCollection)
          .doc(user.uid)
          .update({
        'linkedUniversityId': FieldValue.delete(),
        'unlinkedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to unlink university: $e');
    }
  }

  /// Deletes university and unlinks from user
  Future<void> deleteUserUniversity() async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final userDoc = await _firestore
          .collection(_usersCollection)
          .doc(user.uid)
          .get();

      if (userDoc.exists) {
        final linkedUniversityId = userDoc.data()?['linkedUniversityId'];
        
        if (linkedUniversityId != null) {
          // Delete university document
          await _firestore
              .collection(_universitiesCollection)
              .doc(linkedUniversityId)
              .delete();

          // Unlink from user
          await unlinkUniversity();
        }
      }
    } catch (e) {
      throw Exception('Failed to delete university: $e');
    }
  }

  /// Gets all universities (for admin or public viewing)
  Future<List<University>> getAllUniversities({
    int? limit,
    String? orderBy,
    bool descending = false,
  }) async {
    try {
      Query query = _firestore.collection(_universitiesCollection);

      if (orderBy != null) {
        query = query.orderBy(orderBy, descending: descending);
      }

      if (limit != null) {
        query = query.limit(limit);
      }

      final querySnapshot = await query.get();
      
      return querySnapshot.docs
          .map((doc) => _mapToUniversity(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      throw Exception('Failed to get universities: $e');
    }
  }

  /// Search universities by name or location
  Future<List<University>> searchUniversities(String searchTerm) async {
    try {
      final querySnapshot = await _firestore
          .collection(_universitiesCollection)
          .where('name', isGreaterThanOrEqualTo: searchTerm)
          .where('name', isLessThan: '${searchTerm}z')
          .get();

      return querySnapshot.docs
          .map((doc) => _mapToUniversity(doc.data(), doc.id))
          .toList();
    } catch (e) {
      throw Exception('Failed to search universities: $e');
    }
  }

  /// Converts University object to Firestore-compatible map
  Map<String, dynamic> _universityToMap(University university) {
    return {
      'uid': university.uid,
      'name': university.name,
      'location': university.location,
      'country': university.country,
      'state': university.state,
      'tuition': university.tuition,
      'requirements': university.requirements,
      'scholarships': university.scholarships.map((s) => _scholarshipToMap(s)).toList(),
      'deadlines': university.deadlines.map((d) => _deadlineToMap(d)).toList(),
      'rating': university.rating,
      'ranking': university.ranking,
      'type': university.type,
      'programs': university.programs,
      'studentCount': university.studentCount,
      'acceptanceRate': university.acceptanceRate,
      'website': university.website,
      'description': university.description,
      'facilities': university.facilities,
      'imageUrl': university.imageUrl,
      'stats': university.stats,
      'notableAlumni': university.notableAlumni,
      'campusInfo': _campusInfoToMap(university.campusInfo),
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  /// Converts Firestore map to University object
  University _mapToUniversity(Map<String, dynamic> map, String id) {
    return University(
      id: id,
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      location: map['location'] ?? '',
      country: map['country'] ?? '',
      state: map['state'] ?? '',
      tuition: map['tuition']?.toInt() ?? 0,
      requirements: List<String>.from(map['requirements'] ?? []),
      scholarships: (map['scholarships'] as List<dynamic>?)
          ?.map((s) => _mapToScholarship(s))
          .toList() ?? [],
      deadlines: (map['deadlines'] as List<dynamic>?)
          ?.map((d) => _mapToDeadline(d))
          .toList() ?? [],
      rating: map['rating']?.toDouble() ?? 0.0,
      ranking: map['ranking']?.toInt() ?? 0,
      type: map['type'] ?? '',
      programs: List<String>.from(map['programs'] ?? []),
      studentCount: map['studentCount']?.toInt() ?? 0,
      acceptanceRate: map['acceptanceRate']?.toDouble() ?? 0.0,
      website: map['website'] ?? '',
      description: map['description'] ?? '',
      facilities: List<String>.from(map['facilities'] ?? []),
      imageUrl: map['imageUrl'] ?? '',
      stats: Map<String, dynamic>.from(map['stats'] ?? {}),
      notableAlumni: List<String>.from(map['notableAlumni'] ?? []),
      campusInfo: _mapToCampusInfo(map['campusInfo'] ?? {}),
    );
  }

  Map<String, dynamic> _scholarshipToMap(Scholarship scholarship) {
    return {
      'name': scholarship.name,
      'type': scholarship.type,
      'amount': scholarship.amount,
      'eligibility': scholarship.eligibility,
      'deadline': scholarship.deadline,
    };
  }

  Scholarship _mapToScholarship(Map<String, dynamic> map) {
    return Scholarship(
      name: map['name'] ?? '',
      type: map['type'] ?? '',
      amount: map['amount']?.toInt() ?? 0,
      eligibility: map['eligibility'] ?? '',
      deadline: map['deadline'] ?? '',
    );
  }

  Map<String, dynamic> _deadlineToMap(Deadline deadline) {
    return {
      'name': deadline.name,
      'date': deadline.date,
      'type': deadline.type,
      'isPriority': deadline.isPriority,
    };
  }

  Deadline _mapToDeadline(Map<String, dynamic> map) {
    return Deadline(
      name: map['name'] ?? '',
      date: map['date'] ?? '',
      type: map['type'] ?? '',
      isPriority: map['isPriority'] ?? false,
    );
  }

  Map<String, dynamic> _campusInfoToMap(CampusInfo campusInfo) {
    return {
      'size': campusInfo.size,
      'setting': campusInfo.setting,
      'housing': campusInfo.housing,
      'clubs': campusInfo.clubs,
      'athletics': campusInfo.athletics,
    };
  }

  CampusInfo _mapToCampusInfo(Map<String, dynamic> map) {
    return CampusInfo(
      size: map['size'] ?? '',
      setting: map['setting'] ?? '',
      housing: Map<String, int>.from(map['housing'] ?? {}),
      clubs: List<String>.from(map['clubs'] ?? []),
      athletics: Map<String, String>.from(map['athletics'] ?? {}),
    );
  }

  /// Stream to listen to user's linked university changes
  Stream<University?> watchUserLinkedUniversity() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value(null);

    return _firestore
        .collection(_usersCollection)
        .doc(user.uid)
        .snapshots()
        .asyncMap((userDoc) async {
      if (!userDoc.exists) return null;
      
      final linkedUniversityId = userDoc.data()?['linkedUniversityId'];
      if (linkedUniversityId == null) return null;

      final universityDoc = await _firestore
          .collection(_universitiesCollection)
          .doc(linkedUniversityId)
          .get();

      if (!universityDoc.exists) return null;

      return _mapToUniversity(universityDoc.data()!, universityDoc.id);
    });
  }
}