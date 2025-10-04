import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import 'package:nextstep/api/admission/model.dart';

class AdmissionRequestController extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collectionName = 'admissionRequests';
  final Logger _logger = Logger();

  List<AdmissionRequest> admissionRequests = [];
  bool isLoading = false;
  String? errorMessage;

  /// Get all admission requests for a specific school
  Future<List<AdmissionRequest>> getAdmissionRequestsForSchool(String schoolId) async {
    try {
      _setLoading(true);
      _logger.d('Fetching admission requests for school: $schoolId');

      final snapshot = await _firestore
          .collection(collectionName)
          .where('schoolId', isEqualTo: schoolId)
          .orderBy('submissionDate', descending: true)
          .get();

      final requests = snapshot.docs.map((doc) => _admissionRequestFromFirestore(doc)).toList();

        admissionRequests = requests;
        notifyListeners();

      _logger.i('Retrieved ${requests.length} admission requests for school $schoolId');
      return requests;
    } catch (e) {
      _logger.e('Error fetching admission requests: $e');
      errorMessage = 'Failed to load admission requests';
      notifyListeners();
      return [];
    } finally {
      _setLoading(false);
    }
  }

  /// Get admission requests by status for a specific school
  Future<List<AdmissionRequest>> getAdmissionRequestsByStatus(String schoolId, String status) async {
    try {
      _setLoading(true);
      _logger.d('Fetching $status admission requests for school: $schoolId');

      final snapshot = await _firestore
          .collection(collectionName)
          .where('schoolId', isEqualTo: schoolId)
          .where('status', isEqualTo: status)
          .orderBy('submissionDate', descending: true)
          .get();

      final requests = snapshot.docs.map((doc) => _admissionRequestFromFirestore(doc)).toList();

      _logger.i('Retrieved ${requests.length} $status admission requests for school $schoolId');
      return requests;
    } catch (e) {
      _logger.e('Error fetching admission requests by status: $e');
      errorMessage = 'Failed to load admission requests';
      return [];
    } finally {
      _setLoading(false);
    }
  }

  /// Get all admission requests (admin function)
  Stream<List<AdmissionRequest>> getAllAdmissionRequests() {
    return _firestore
        .collection(collectionName)
        .orderBy('submissionDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => _admissionRequestFromFirestore(doc))
            .toList());
  }

  /// Get a single admission request by ID
  Future<AdmissionRequest?> getAdmissionRequest(String requestId) async {
    try {
      final doc = await _firestore.collection(collectionName).doc(requestId).get();
      if (doc.exists) {
        return _admissionRequestFromFirestore(doc);
      }
      return null;
    } catch (e) {
      _logger.e('Error fetching admission request: $e');
      return null;
    }
  }

  /// Update admission request status
  Future<bool> updateAdmissionRequestStatus(
    String requestId,
    String newStatus,
    String reviewerId,
    String reviewerName,
  ) async {
    try {
      _setLoading(true);
      _clearError();

      await _firestore.collection(collectionName).doc(requestId).update({
        'status': newStatus,
        'reviewDate': DateTime.now().toIso8601String(),
        'reviewerId': reviewerId,
        'reviewerName': reviewerName,
      });

      // Update local list
      final index = admissionRequests.indexWhere((request) => request.id == requestId);
      if (index != -1) {
        admissionRequests[index] = admissionRequests[index].copyWith(
          status: newStatus,
          reviewDate: DateTime.now().toIso8601String(),
          reviewerId: reviewerId,
          reviewerName: reviewerName,
        );
        notifyListeners();
      }

      _logger.i('Updated admission request $requestId status to $newStatus');
      return true;
    } catch (e) {
      _logger.e('Error updating admission request status: $e');
      errorMessage = 'Failed to update admission request';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Create a new admission request (for students)
  Future<bool> createAdmissionRequest(AdmissionRequest request) async {
    try {
      _setLoading(true);
      _clearError();

      final requestData = request.toJson();
      requestData['submissionDate'] = DateTime.now().toIso8601String();

      await _firestore.collection(collectionName).doc(request.id).set(requestData);

      _logger.i('Created admission request for student: ${request.studentName}');
      return true;
    } catch (e) {
      _logger.e('Error creating admission request: $e');
      errorMessage = 'Failed to submit admission request';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Delete an admission request
  Future<bool> deleteAdmissionRequest(String requestId) async {
    try {
      _setLoading(true);
      _clearError();

      await _firestore.collection(collectionName).doc(requestId).delete();

      // Remove from local list
      admissionRequests.removeWhere((request) => request.id == requestId);
      notifyListeners();

      _logger.i('Deleted admission request: $requestId');
      return true;
    } catch (e) {
      _logger.e('Error deleting admission request: $e');
      errorMessage = 'Failed to delete admission request';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Get admission requests count by status for a school
  Future<Map<String, int>> getAdmissionRequestsCount(String schoolId) async {
    try {
      final pendingSnapshot = await _firestore
          .collection(collectionName)
          .where('schoolId', isEqualTo: schoolId)
          .where('status', isEqualTo: 'pending')
          .get();

      final approvedSnapshot = await _firestore
          .collection(collectionName)
          .where('schoolId', isEqualTo: schoolId)
          .where('status', isEqualTo: 'approved')
          .get();

      final rejectedSnapshot = await _firestore
          .collection(collectionName)
          .where('schoolId', isEqualTo: schoolId)
          .where('status', isEqualTo: 'rejected')
          .get();

      return {
        'pending': pendingSnapshot.docs.length,
        'approved': approvedSnapshot.docs.length,
        'rejected': rejectedSnapshot.docs.length,
        'total': pendingSnapshot.docs.length + approvedSnapshot.docs.length + rejectedSnapshot.docs.length,
      };
    } catch (e) {
      _logger.e('Error getting admission requests count: $e');
      return {'pending': 0, 'approved': 0, 'rejected': 0, 'total': 0};
    }
  }

  /// Convert Firestore document to AdmissionRequest object
  AdmissionRequest _admissionRequestFromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AdmissionRequest.fromJson(data..addAll({'id': doc.id}));
  }

  /// Private method to set loading state
  void _setLoading(bool loading) {
    isLoading = loading;
    notifyListeners();
  }

  /// Private method to clear error
  void _clearError() {
    errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
  }
}
