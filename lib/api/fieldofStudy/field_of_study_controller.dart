import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:nextstep/api/fieldofStudy/model.dart';

class FieldOfStudyController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collectionName = 'fieldsOfStudy';

  // Create a new field of study
  Future<void> createFieldOfStudy(FieldOfStudy field) async {
    try {
      print('DEBUG: Creating field in Firestore: ${field.title}');
      await _firestore.collection(collectionName).doc(field.title).set({
        'title': field.title,
        'description': field.description,
        'icon': field.icon.codePoint, // Store as codePoint for tree shaking compatibility
        'color': field.color.value,
        'opportunities': field.opportunities,
        'salaryRange': field.salaryRange,
        'growth': field.growth,
        'duration': field.duration,
        'prerequisites': field.prerequisites,
        'skills': field.skills,
        'universities': field.universities,
        'workEnvironment': field.workEnvironment,
        'jobOutlook': field.jobOutlook,
        'dayInLife': field.dayInLife,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print('DEBUG: Successfully created field in Firestore: ${field.title}');
    } catch (e) {
      print('DEBUG: Error creating field ${field.title}: $e');
      throw Exception('Failed to create field of study: $e');
    }
  }

  // Get a single field of study by ID
  Future<FieldOfStudy?> getFieldOfStudy(String id) async {
    try {
      final doc = await _firestore.collection(collectionName).doc(id).get();
      if (doc.exists) {
        return _fieldFromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get field of study: $e');
    }
  }

  // Get all fields of study
  Future<List<FieldOfStudy>> getFieldsOfStudy() async {
    try {
      print('DEBUG: Fetching all fields from Firestore...');
      final snapshot = await _firestore.collection(collectionName).orderBy('title').get();
      final fields = snapshot.docs.map((doc) => _fieldFromFirestore(doc)).toList();
      print('DEBUG: Retrieved ${fields.length} fields from Firestore');
      return fields;
    } catch (e) {
      print('DEBUG: Error fetching fields: $e');
      throw Exception('Failed to get fields of study: $e');
    }
  }

  // Update a field of study
  Future<void> updateFieldOfStudy(FieldOfStudy field) async {
    try {
      await _firestore.collection(collectionName).doc(field.title).update({
        'title': field.title,
        'description': field.description,
        'icon': field.icon.codePoint,
        'color': field.color.value,
        'opportunities': field.opportunities,
        'salaryRange': field.salaryRange,
        'growth': field.growth,
        'duration': field.duration,
        'prerequisites': field.prerequisites,
        'skills': field.skills,
        'universities': field.universities,
        'workEnvironment': field.workEnvironment,
        'jobOutlook': field.jobOutlook,
        'dayInLife': field.dayInLife,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update field of study: $e');
    }
  }

  // Create sample fields of study for testing
  Future<void> createSampleFieldsOfStudy() async {
    print('DEBUG: Starting to create sample fields of study...');
    final sampleFields = [
      FieldOfStudy(
        title: 'Computer Science',
        description: 'Study of computers, computational systems, and software development. Learn programming, algorithms, and system design.',
        icon: Icons.computer,
        color: Colors.blue,
        opportunities: ['Software Developer', 'Data Scientist', 'System Analyst', 'Web Developer', 'AI Engineer'],
        salaryRange: '\$80,000 - \$150,000',
        growth: '22% (Much faster than average)',
        duration: '4 years',
        prerequisites: ['Mathematics', 'Physics', 'Strong analytical skills'],
        skills: ['Programming (Java, Python, C++)', 'Problem Solving', 'Data Structures', 'Algorithms'],
        universities: ['MIT', 'Stanford', 'Carnegie Mellon', 'UC Berkeley'],
        workEnvironment: 'Office, remote work, tech companies, startups',
        jobOutlook: 'Excellent - High demand in tech industry',
        dayInLife: 'Writing code, debugging, attending meetings, learning new technologies, collaborating with teams',
      ),
      FieldOfStudy(
        title: 'Medicine',
        description: 'Comprehensive study of human health, diseases, and medical treatment. Training to become a physician or medical specialist.',
        icon: Icons.local_hospital,
        color: Colors.red,
        opportunities: ['Physician', 'Surgeon', 'Pediatrician', 'Cardiologist', 'Neurologist'],
        salaryRange: '\$200,000 - \$400,000',
        growth: '3% (Average)',
        duration: '4 years + residency',
        prerequisites: ['Biology', 'Chemistry', 'Physics', 'High GPA'],
        skills: ['Patient Care', 'Diagnosis', 'Surgery', 'Medical Knowledge', 'Communication'],
        universities: ['Harvard Medical', 'Johns Hopkins', 'Mayo Clinic', 'Stanford Medicine'],
        workEnvironment: 'Hospitals, clinics, private practice, research labs',
        jobOutlook: 'Good - Always needed healthcare professionals',
        dayInLife: 'Patient consultations, surgeries, rounds, research, continuing education',
      ),
      FieldOfStudy(
        title: 'Business Administration',
        description: 'Study of business operations, management principles, and organizational leadership. Develop skills for corporate success.',
        icon: Icons.business,
        color: Colors.green,
        opportunities: ['CEO', 'Marketing Manager', 'HR Director', 'Financial Analyst', 'Operations Manager'],
        salaryRange: '\$60,000 - \$200,000',
        growth: '7% (Average)',
        duration: '4 years',
        prerequisites: ['Mathematics', 'English', 'Leadership potential'],
        skills: ['Leadership', 'Strategic Planning', 'Financial Analysis', 'Marketing', 'Communication'],
        universities: ['Harvard Business', 'Wharton', 'INSEAD', 'London Business School'],
        workEnvironment: 'Corporate offices, consulting firms, startups, government',
        jobOutlook: 'Good - Versatile degree for many industries',
        dayInLife: 'Meetings, strategic planning, team management, financial analysis, client interactions',
      ),
      FieldOfStudy(
        title: 'Mechanical Engineering',
        description: 'Design, analysis, and manufacturing of mechanical systems. Apply physics and materials science to solve real-world problems.',
        icon: Icons.build,
        color: Colors.orange,
        opportunities: ['Mechanical Engineer', 'Design Engineer', 'Project Manager', 'Manufacturing Engineer', 'Automotive Engineer'],
        salaryRange: '\$70,000 - \$120,000',
        growth: '4% (Average)',
        duration: '4 years',
        prerequisites: ['Physics', 'Mathematics', 'Chemistry', 'Problem-solving skills'],
        skills: ['CAD Design', 'Thermodynamics', 'Materials Science', 'Project Management', 'Manufacturing'],
        universities: ['MIT', 'Georgia Tech', 'Purdue', 'University of Michigan'],
        workEnvironment: 'Manufacturing plants, design firms, automotive industry, aerospace',
        jobOutlook: 'Stable - Essential for manufacturing and design',
        dayInLife: 'Designing systems, testing prototypes, collaborating with teams, project management',
      ),
      FieldOfStudy(
        title: 'Psychology',
        description: 'Scientific study of mind and behavior. Understand human cognition, emotions, and social interactions.',
        icon: Icons.psychology,
        color: Colors.purple,
        opportunities: ['Clinical Psychologist', 'Counselor', 'HR Specialist', 'Market Researcher', 'Professor'],
        salaryRange: '\$50,000 - \$120,000',
        growth: '6% (Average)',
        duration: '4 years + graduate studies',
        prerequisites: ['Biology', 'Statistics', 'Research methods'],
        skills: ['Research', 'Data Analysis', 'Counseling', 'Communication', 'Empathy'],
        universities: ['Stanford', 'UCLA', 'Yale', 'University of Pennsylvania'],
        workEnvironment: 'Clinics, schools, corporations, research institutions',
        jobOutlook: 'Good - Growing mental health awareness',
        dayInLife: 'Client sessions, research, assessments, writing reports, community work',
      ),
      FieldOfStudy(
        title: 'Environmental Science',
        description: 'Study of environmental systems and human impact. Develop solutions for sustainability and conservation.',
        icon: Icons.eco,
        color: Colors.teal,
        opportunities: ['Environmental Scientist', 'Conservation Biologist', 'Sustainability Consultant', 'Policy Advisor', 'Researcher'],
        salaryRange: '\$55,000 - \$100,000',
        growth: '8% (Faster than average)',
        duration: '4 years',
        prerequisites: ['Biology', 'Chemistry', 'Environmental awareness'],
        skills: ['Data Collection', 'GIS Mapping', 'Policy Analysis', 'Research', 'Communication'],
        universities: ['UC Berkeley', 'University of Washington', 'Yale', 'University of Michigan'],
        workEnvironment: 'Field work, laboratories, government agencies, NGOs',
        jobOutlook: 'Excellent - Growing environmental concerns',
        dayInLife: 'Field research, data analysis, policy development, community education',
      ),
      FieldOfStudy(
        title: 'Architecture',
        description: 'Design and planning of buildings and spaces. Combine creativity with technical knowledge for functional design.',
        icon: Icons.account_balance,
        color: Colors.brown,
        opportunities: ['Architect', 'Urban Planner', 'Interior Designer', 'Landscape Architect', 'Project Manager'],
        salaryRange: '\$60,000 - \$130,000',
        growth: '3% (Slower than average)',
        duration: '5 years + internship',
        prerequisites: ['Mathematics', 'Physics', 'Artistic ability', 'Design skills'],
        skills: ['AutoCAD', 'Design Thinking', 'Project Management', 'Building Codes', 'Sustainability'],
        universities: ['MIT', 'Harvard GSD', 'Yale', 'University of Virginia'],
        workEnvironment: 'Architecture firms, construction companies, government, private practice',
        jobOutlook: 'Stable - Dependent on construction industry',
        dayInLife: 'Client meetings, design development, site visits, coordination with engineers',
      ),
      FieldOfStudy(
        title: 'Data Science',
        description: 'Extract insights from large datasets using statistical and computational methods. Bridge between IT and business.',
        icon: Icons.analytics,
        color: Colors.indigo,
        opportunities: ['Data Scientist', 'Data Analyst', 'Machine Learning Engineer', 'Business Intelligence Analyst', 'Data Engineer'],
        salaryRange: '\$90,000 - \$160,000',
        growth: '35% (Much faster than average)',
        duration: '4 years',
        prerequisites: ['Mathematics', 'Statistics', 'Programming', 'Analytical thinking'],
        skills: ['Python', 'R', 'SQL', 'Machine Learning', 'Statistical Analysis', 'Data Visualization'],
        universities: ['Carnegie Mellon', 'MIT', 'Stanford', 'UC Berkeley'],
        workEnvironment: 'Tech companies, finance, healthcare, research institutions',
        jobOutlook: 'Excellent - High demand across industries',
        dayInLife: 'Data analysis, model building, presenting insights, coding, team collaboration',
      ),
      FieldOfStudy(
        title: 'Law',
        description: 'Study of legal systems, principles, and practice. Training for legal profession and justice system.',
        icon: Icons.gavel,
        color: Colors.grey,
        opportunities: ['Lawyer', 'Judge', 'Legal Consultant', 'Corporate Counsel', 'Legal Aid Attorney'],
        salaryRange: '\$70,000 - \$200,000',
        growth: '4% (Average)',
        duration: '3 years + bar exam',
        prerequisites: ['English', 'History', 'Critical thinking', 'Research skills'],
        skills: ['Legal Research', 'Public Speaking', 'Writing', 'Negotiation', 'Critical Analysis'],
        universities: ['Harvard Law', 'Yale Law', 'Stanford Law', 'Columbia Law'],
        workEnvironment: 'Law firms, courts, corporations, government agencies',
        jobOutlook: 'Good - Always needed legal expertise',
        dayInLife: 'Client consultations, legal research, court appearances, document preparation',
      ),
      FieldOfStudy(
        title: 'Biotechnology',
        description: 'Application of biological systems for technological advancement. Combine biology with engineering principles.',
        icon: Icons.biotech,
        color: Colors.lime,
        opportunities: ['Biotech Researcher', 'Lab Manager', 'Quality Control', 'Regulatory Affairs', 'Sales Representative'],
        salaryRange: '\$70,000 - \$140,000',
        growth: '7% (Average)',
        duration: '4 years',
        prerequisites: ['Biology', 'Chemistry', 'Mathematics', 'Laboratory skills'],
        skills: ['Lab Techniques', 'Research Methods', 'Data Analysis', 'Regulatory Knowledge', 'Project Management'],
        universities: ['MIT', 'Johns Hopkins', 'UC San Diego', 'University of Wisconsin'],
        workEnvironment: 'Laboratories, pharmaceutical companies, research institutions, biotech firms',
        jobOutlook: 'Good - Growing biotech industry',
        dayInLife: 'Laboratory research, data analysis, regulatory compliance, product development',
      ),
      FieldOfStudy(
        title: 'Journalism',
        description: 'Gathering, assessing, and presenting news and information. Develop skills in communication and media.',
        icon: Icons.article,
        color: Colors.amber,
        opportunities: ['Journalist', 'Editor', 'News Anchor', 'Content Creator', 'Public Relations'],
        salaryRange: '\$35,000 - \$90,000',
        growth: '-9% (Declining)',
        duration: '4 years',
        prerequisites: ['English', 'Communication', 'Curiosity', 'Writing skills'],
        skills: ['Writing', 'Interviewing', 'Research', 'Digital Media', 'Ethics'],
        universities: ['Columbia', 'Northwestern', 'NYU', 'University of Missouri'],
        workEnvironment: 'Newsrooms, broadcasting studios, digital media, freelance',
        jobOutlook: 'Challenging - Digital transformation affecting traditional media',
        dayInLife: 'Research, interviews, writing articles, editing, social media engagement',
      ),
      FieldOfStudy(
        title: 'Civil Engineering',
        description: 'Design and construction of infrastructure projects. Ensure safety and functionality of public works.',
        icon: Icons.engineering,
        color: Colors.cyan,
        opportunities: ['Civil Engineer', 'Structural Engineer', 'Project Manager', 'Environmental Engineer', 'Transportation Engineer'],
        salaryRange: '\$65,000 - \$120,000',
        growth: '7% (Average)',
        duration: '4 years',
        prerequisites: ['Mathematics', 'Physics', 'Chemistry', 'Problem-solving'],
        skills: ['Structural Analysis', 'Project Management', 'AutoCAD', 'Surveying', 'Construction Management'],
        universities: ['MIT', 'UC Berkeley', 'Georgia Tech', 'University of Illinois'],
        workEnvironment: 'Construction sites, design offices, government agencies, consulting firms',
        jobOutlook: 'Good - Infrastructure development continues',
        dayInLife: 'Site inspections, design work, project coordination, safety compliance',
      ),
      FieldOfStudy(
        title: 'Finance',
        description: 'Study of money management, investment, and financial systems. Essential for business and personal finance.',
        icon: Icons.attach_money,
        color: Colors.green.shade800,
        opportunities: ['Financial Analyst', 'Investment Banker', 'Financial Advisor', 'Risk Manager', 'Portfolio Manager'],
        salaryRange: '\$70,000 - \$200,000',
        growth: '6% (Average)',
        duration: '4 years',
        prerequisites: ['Mathematics', 'Economics', 'Analytical skills', 'Attention to detail'],
        skills: ['Financial Modeling', 'Risk Assessment', 'Investment Analysis', 'Excel', 'Communication'],
        universities: ['Wharton', 'Harvard Business', 'London School of Economics', 'NYU Stern'],
        workEnvironment: 'Banks, investment firms, corporations, consulting, insurance',
        jobOutlook: 'Good - Financial expertise always in demand',
        dayInLife: 'Market analysis, client meetings, risk assessment, portfolio management',
      ),
      FieldOfStudy(
        title: 'Education',
        description: 'Study of learning, teaching methods, and educational systems. Prepare for careers in teaching and administration.',
        icon: Icons.school,
        color: Colors.blue.shade700,
        opportunities: ['Teacher', 'Principal', 'Curriculum Developer', 'Education Consultant', 'Professor'],
        salaryRange: '\$45,000 - \$90,000',
        growth: '1% (Slower than average)',
        duration: '4 years + certification',
        prerequisites: ['Communication', 'Subject knowledge', 'Patience', 'Organization'],
        skills: ['Teaching', 'Classroom Management', 'Curriculum Development', 'Assessment', 'Communication'],
        universities: ['Harvard Graduate School of Education', 'Stanford', 'Teachers College Columbia', 'University of Pennsylvania'],
        workEnvironment: 'Schools, universities, educational organizations, government',
        jobOutlook: 'Stable - Teachers always needed',
        dayInLife: 'Lesson planning, teaching, grading, parent meetings, professional development',
      ),
      FieldOfStudy(
        title: 'Marketing',
        description: 'Understanding consumer behavior and promoting products/services. Combine creativity with business strategy.',
        icon: Icons.campaign,
        color: Colors.pink,
        opportunities: ['Marketing Manager', 'Brand Manager', 'Digital Marketer', 'Market Researcher', 'Advertising Executive'],
        salaryRange: '\$60,000 - \$130,000',
        growth: '10% (Faster than average)',
        duration: '4 years',
        prerequisites: ['Communication', 'Psychology', 'Creativity', 'Business knowledge'],
        skills: ['Digital Marketing', 'SEO', 'Content Creation', 'Data Analysis', 'Brand Management'],
        universities: ['Northwestern Kellogg', 'University of Pennsylvania Wharton', 'NYU Stern', 'University of Michigan Ross'],
        workEnvironment: 'Marketing agencies, corporations, advertising firms, digital media',
        jobOutlook: 'Excellent - Digital marketing growth',
        dayInLife: 'Campaign planning, content creation, data analysis, client presentations',
      ),
      FieldOfStudy(
        title: 'Pharmacy',
        description: 'Study of medications and their effects on human health. Training for pharmaceutical care and research.',
        icon: Icons.local_pharmacy,
        color: Colors.green.shade600,
        opportunities: ['Pharmacist', 'Clinical Pharmacist', 'Research Scientist', 'Pharmaceutical Sales', 'Hospital Pharmacy Director'],
        salaryRange: '\$100,000 - \$140,000',
        growth: '-3% (Declining)',
        duration: '4 years + PharmD',
        prerequisites: ['Chemistry', 'Biology', 'Mathematics', 'Attention to detail'],
        skills: ['Medication Management', 'Patient Counseling', 'Research', 'Regulatory Knowledge', 'Communication'],
        universities: ['University of California San Francisco', 'University of North Carolina', 'University of Minnesota', 'University of Texas'],
        workEnvironment: 'Pharmacies, hospitals, pharmaceutical companies, research labs',
        jobOutlook: 'Moderate - Competition from online pharmacies',
        dayInLife: 'Medication dispensing, patient counseling, inventory management, research',
      ),
      FieldOfStudy(
        title: 'Aerospace Engineering',
        description: 'Design and development of aircraft and spacecraft. Apply advanced physics and engineering principles.',
        icon: Icons.flight,
        color: Colors.blue.shade900,
        opportunities: ['Aerospace Engineer', 'Aircraft Designer', 'Mission Specialist', 'Research Engineer', 'Project Manager'],
        salaryRange: '\$80,000 - \$140,000',
        growth: '6% (Average)',
        duration: '4 years',
        prerequisites: ['Physics', 'Mathematics', 'Chemistry', 'Problem-solving skills'],
        skills: ['Aerodynamics', 'Propulsion Systems', 'Materials Science', 'CAD Design', 'Testing'],
        universities: ['MIT', 'Georgia Tech', 'Purdue', 'University of Michigan'],
        workEnvironment: 'Aerospace companies, NASA, defense contractors, research institutions',
        jobOutlook: 'Good - Space exploration and aviation growth',
        dayInLife: 'Design work, testing, research, collaboration with teams, project management',
      ),
      FieldOfStudy(
        title: 'Social Work',
        description: 'Helping individuals, families, and communities cope with challenges. Advocate for social justice and support systems.',
        icon: Icons.people,
        color: Colors.orange.shade700,
        opportunities: ['Social Worker', 'Case Manager', 'Counselor', 'Community Organizer', 'Policy Advocate'],
        salaryRange: '\$45,000 - \$75,000',
        growth: '9% (Faster than average)',
        duration: '4 years + MSW',
        prerequisites: ['Psychology', 'Sociology', 'Empathy', 'Communication skills'],
        skills: ['Counseling', 'Case Management', 'Advocacy', 'Assessment', 'Crisis Intervention'],
        universities: ['University of Michigan', 'Washington University', 'University of Chicago', 'Columbia'],
        workEnvironment: 'Social service agencies, hospitals, schools, government, non-profits',
        jobOutlook: 'Excellent - Growing need for social services',
        dayInLife: 'Client assessments, counseling, resource coordination, advocacy, documentation',
      ),
      FieldOfStudy(
        title: 'Veterinary Medicine',
        description: 'Health care for animals. Study animal diseases, treatment, and welfare.',
        icon: Icons.pets,
        color: Colors.green.shade400,
        opportunities: ['Veterinarian', 'Veterinary Surgeon', 'Animal Researcher', 'Zoo Veterinarian', 'Public Health Veterinarian'],
        salaryRange: '\$80,000 - \$130,000',
        growth: '17% (Much faster than average)',
        duration: '4 years + DVM',
        prerequisites: ['Biology', 'Chemistry', 'Animal science', 'Compassion'],
        skills: ['Animal Care', 'Surgery', 'Diagnosis', 'Client Communication', 'Business Management'],
        universities: ['University of California Davis', 'Cornell', 'University of Pennsylvania', 'North Carolina State'],
        workEnvironment: 'Veterinary clinics, animal hospitals, zoos, research labs, farms',
        jobOutlook: 'Excellent - Increasing pet ownership and animal care',
        dayInLife: 'Animal examinations, surgeries, client consultations, emergency care, preventive care',
      ),
      FieldOfStudy(
        title: 'International Relations',
        description: 'Study of relationships between countries and international organizations. Understand global politics and diplomacy.',
        icon: Icons.public,
        color: Colors.blue.shade600,
        opportunities: ['Diplomat', 'Foreign Service Officer', 'Policy Analyst', 'International Business Consultant', 'NGO Director'],
        salaryRange: '\$60,000 - \$120,000',
        growth: '6% (Average)',
        duration: '4 years',
        prerequisites: ['Political Science', 'History', 'Foreign languages', 'Cultural awareness'],
        skills: ['Policy Analysis', 'Negotiation', 'Research', 'Cross-cultural Communication', 'Strategic Thinking'],
        universities: ['Georgetown', 'Harvard Kennedy', 'Johns Hopkins SAIS', 'Tufts Fletcher'],
        workEnvironment: 'Government agencies, international organizations, NGOs, corporations, think tanks',
        jobOutlook: 'Good - Global interconnectedness increases demand',
        dayInLife: 'Policy research, diplomatic meetings, international travel, crisis management',
      ),
    ];

    for (final field in sampleFields) {
      print('DEBUG: Creating field: ${field.title}');
      try {
        await createFieldOfStudy(field);
        print('DEBUG: Successfully created field: ${field.title}');
      } catch (e) {
        print('DEBUG: Failed to create field ${field.title}: $e');
      }
    }
    print('DEBUG: Finished creating all sample fields');
  }

  // Search fields of study by title
  Stream<List<FieldOfStudy>> searchFields(String query) {
    return _firestore
        .collection(collectionName)
        .where('title', isGreaterThanOrEqualTo: query)
        .where('title', isLessThan: '${query}z')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => _fieldFromFirestore(doc))
            .toList());
  }

  // Convert Firestore document to FieldOfStudy object
  FieldOfStudy _fieldFromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return FieldOfStudy(
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      icon: _getIconFromData(data['icon']),
      color: Color(data['color'] ?? Colors.blue.value),
      opportunities: List<String>.from(data['opportunities'] ?? []),
      salaryRange: data['salaryRange'] ?? 'Not specified',
      growth: data['growth'] ?? 'Not specified',
      duration: data['duration'] ?? 'Not specified',
      prerequisites: List<String>.from(data['prerequisites'] ?? []),
      skills: List<String>.from(data['skills'] ?? []),
      universities: List<String>.from(data['universities'] ?? []),
      workEnvironment: data['workEnvironment'] ?? 'Not specified',
      jobOutlook: data['jobOutlook'] ?? 'Not specified',
      dayInLife: data['dayInLife'] ?? 'Not specified',
    );
  }

  // Helper method to get IconData from Firestore data with fallback
  IconData _getIconFromData(dynamic iconData) {
    if (iconData is int) {
      // Try to create IconData from the stored codePoint
      try {
        return IconData(iconData, fontFamily: 'MaterialIcons');
      } catch (e) {
        print('DEBUG: Failed to create IconData from codePoint: $iconData, using fallback');
      }
    }

    // Fallback to common icons based on field type
    return Icons.school; // Default fallback
  }
}
