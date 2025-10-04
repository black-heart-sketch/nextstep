class University {
  final String id;
  final String uid;
  final String name;
  final String location;
  final String country;
  final String state;
  final int tuition;
  final List<String> requirements;
  final List<Scholarship> scholarships;
  final List<Deadline> deadlines;
  final double rating;
  final int ranking;
  final String type; // Public, Private, Community
  final List<String> programs;
  final int studentCount;
  final double acceptanceRate;
  final String website;
  final String description;
  final List<String> facilities;
  final String imageUrl;
  final Map<String, dynamic> stats;
  final List<String> notableAlumni;
  final CampusInfo campusInfo;

  University({
    required this.id,
    required this.uid,
    required this.name,
    required this.location,
    required this.country,
    required this.state,
    required this.tuition,
    required this.requirements,
    required this.scholarships,
    required this.deadlines,
    required this.rating,
    required this.ranking,
    required this.type,
    required this.programs,
    required this.studentCount,
    required this.acceptanceRate,
    required this.website,
    required this.description,
    required this.facilities,
    required this.imageUrl,
    required this.stats,
    required this.notableAlumni,
    required this.campusInfo,
  });
}

class Scholarship {
  final String name;
  final String type;
  final int amount;
  final String eligibility;
  final String deadline;

  Scholarship({
    required this.name,
    required this.type,
    required this.amount,
    required this.eligibility,
    required this.deadline,
  });
}

class Deadline {
  final String name;
  final String date;
  final String type; // Early Action, Regular, etc.
  final bool isPriority;

  Deadline({
    required this.name,
    required this.date,
    required this.type,
    required this.isPriority,
  });
}

class CampusInfo {
  final String size;
  final String setting; // Urban, Suburban, Rural
  final Map<String, int> housing;
  final List<String> clubs;
  final Map<String, String> athletics;

  CampusInfo({
    required this.size,
    required this.setting,
    required this.housing,
    required this.clubs,
    required this.athletics,
  });
}
