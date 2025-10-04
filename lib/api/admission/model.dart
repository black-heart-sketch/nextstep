class AdmissionRequest {
  final String id;
  final String studentId;
  final String studentName;
  final String studentEmail;
  final String schoolId;
  final String schoolName;
  final String status; // pending, approved, rejected
  final String submissionDate;
  final String reviewDate;
  final String? reviewerId;
  final String? reviewerName;
  final Map<String, dynamic> academicInfo; // GPA, subjects, grades, etc.
  final String? personalStatement;
  final String? reasonForApplication;
  final String applicationType; // regular, scholarship, transfer, etc.

  AdmissionRequest({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.studentEmail,
    required this.schoolId,
    required this.schoolName,
    required this.status,
    required this.submissionDate,
    required this.reviewDate,
    this.reviewerId,
    this.reviewerName,
    required this.academicInfo,
    this.personalStatement,
    this.reasonForApplication,
    required this.applicationType,
  });

  factory AdmissionRequest.fromJson(Map<String, dynamic> json) {
    return AdmissionRequest(
      id: json['id'] ?? '',
      studentId: json['studentId'] ?? '',
      studentName: json['studentName'] ?? '',
      studentEmail: json['studentEmail'] ?? '',
      schoolId: json['schoolId'] ?? '',
      schoolName: json['schoolName'] ?? '',
      status: json['status'] ?? 'pending',
      submissionDate: json['submissionDate'] ?? '',
      reviewDate: json['reviewDate'] ?? '',
      reviewerId: json['reviewerId'],
      reviewerName: json['reviewerName'],
      academicInfo: Map<String, dynamic>.from(json['academicInfo'] ?? {}),
      personalStatement: json['personalStatement'],
      reasonForApplication: json['reasonForApplication'],
      applicationType: json['applicationType'] ?? 'regular',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentId': studentId,
      'studentName': studentName,
      'studentEmail': studentEmail,
      'schoolId': schoolId,
      'schoolName': schoolName,
      'status': status,
      'submissionDate': submissionDate,
      'reviewDate': reviewDate,
      'reviewerId': reviewerId,
      'reviewerName': reviewerName,
      'academicInfo': academicInfo,
      'personalStatement': personalStatement,
      'reasonForApplication': reasonForApplication,
      'applicationType': applicationType,
    };
  }

  AdmissionRequest copyWith({
    String? id,
    String? studentId,
    String? studentName,
    String? studentEmail,
    String? schoolId,
    String? schoolName,
    String? status,
    String? submissionDate,
    String? reviewDate,
    String? reviewerId,
    String? reviewerName,
    Map<String, dynamic>? academicInfo,
    String? personalStatement,
    String? reasonForApplication,
    String? applicationType,
  }) {
    return AdmissionRequest(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      studentEmail: studentEmail ?? this.studentEmail,
      schoolId: schoolId ?? this.schoolId,
      schoolName: schoolName ?? this.schoolName,
      status: status ?? this.status,
      submissionDate: submissionDate ?? this.submissionDate,
      reviewDate: reviewDate ?? this.reviewDate,
      reviewerId: reviewerId ?? this.reviewerId,
      reviewerName: reviewerName ?? this.reviewerName,
      academicInfo: academicInfo ?? this.academicInfo,
      personalStatement: personalStatement ?? this.personalStatement,
      reasonForApplication: reasonForApplication ?? this.reasonForApplication,
      applicationType: applicationType ?? this.applicationType,
    );
  }
}
