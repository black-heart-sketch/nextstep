import 'package:flutter/material.dart';

class FieldOfStudy {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final List<String> opportunities;
  final String salaryRange;
  final String growth;
  final String duration;
  final List<String> prerequisites;
  final List<String> skills;
  final List<String> universities;
  final String workEnvironment;
  final String jobOutlook;
  final String dayInLife;

  FieldOfStudy({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.opportunities,
    required this.salaryRange,
    required this.growth,
    required this.duration,
    required this.prerequisites,
    required this.skills,
    required this.universities,
    required this.workEnvironment,
    required this.jobOutlook,
    required this.dayInLife,
  });
}