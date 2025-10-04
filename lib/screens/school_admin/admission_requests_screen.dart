import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nextstep/api/admission/admission_controller.dart';
import 'package:nextstep/api/admission/model.dart';
import 'package:nextstep/api/universities/controller.dart';
import 'package:nextstep/api/universities/model.dart';

class AdmissionRequestsScreen extends StatefulWidget {
  const AdmissionRequestsScreen({Key? key}) : super(key: key);
  static const routeName = '/admission-requests';

  @override
  State<AdmissionRequestsScreen> createState() => _AdmissionRequestsScreenState();
}

class _AdmissionRequestsScreenState extends State<AdmissionRequestsScreen> {
  University? _linkedUniversity;
  bool _isUniversityLoading = true;
  String? _universityErrorMessage;

  @override
  void initState() {
    super.initState();
    _loadUserUniversity();
  }

  Future<void> _loadUserUniversity() async {
    try {
      setState(() {
        _isUniversityLoading = true;
        _universityErrorMessage = null;
      });
      final universityController = Provider.of<UniversityController>(context, listen: false);
      final university = await universityController.getUserLinkedUniversity();
      setState(() {
        _linkedUniversity = university;
        if (university != null) {
          Provider.of<AdmissionRequestController>(context, listen: false)
              .getAdmissionRequestsForSchool(university.id);
        } else {
          _universityErrorMessage = 'No university linked to this account.';
        }
      });
    } catch (e) {
      setState(() {
        _universityErrorMessage = 'Failed to load university: $e';
      });
    } finally {
      setState(() {
        _isUniversityLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admission Requests'),
      ),
      body: _isUniversityLoading
          ? const Center(child: CircularProgressIndicator())
          : _universityErrorMessage != null
              ? Center(child: Text('Error: $_universityErrorMessage'))
              : _linkedUniversity == null
                  ? const Center(child: Text('No university linked to this account.'))
                  : Consumer<AdmissionRequestController>(
                      builder: (context, controller, child) {
                        if (controller.isLoading) {
                          return const Center(child: CircularProgressIndicator());
                        } else if (controller.errorMessage != null) {
                          return Center(
                            child: Text('Error: ${controller.errorMessage}'),
                          );
                        } else if (controller.admissionRequests.isEmpty) {
                          return Center(
                            child: Text('No admission requests found for ${_linkedUniversity!.name}.'),
                          );
                        } else {
                          return ListView.builder(
                            itemCount: controller.admissionRequests.length,
                            itemBuilder: (context, index) {
                              final request = controller.admissionRequests[index];
                              return Card(
                                margin: const EdgeInsets.all(8.0),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Student: ${request.studentName}',
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text('Status: ${request.status}'),
                                      Text('Application Type: ${request.applicationType}'),
                                      Text('Submission Date: ${request.submissionDate.substring(0, 10)}'),
                                      Align(
                                        alignment: Alignment.bottomRight,
                                        child: ElevatedButton(
                                          onPressed: () {
                                            // TODO: Implement navigation to request detail screen
                                            print('View details for ${request.studentName}');
                                          },
                                          child: const Text('View Details'),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        }
                      },
                    ),
    );
  }
}