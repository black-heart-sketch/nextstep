import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:nextstep/api/fieldofStudy/field_of_study_controller.dart';
import 'package:nextstep/api/fieldofStudy/model.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});
  static const routeName = '/explore';

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  final TextEditingController _searchController = TextEditingController();
  List<FieldOfStudy> filteredFields = [];
  final fieldOfStudyController = FieldOfStudyController();
  final controller = FieldOfStudyController();
  
   List<FieldOfStudy> fields = [
    // FieldOfStudy(
    //   title: 'Computer Science',
    //   description: 'Explore the world of computing and software development',
    //   icon: Icons.computer,
    //   color: Colors.blue,
    //   opportunities: [
    //     'Software Engineer',
    //     'Data Scientist',
    //     'Cybersecurity Analyst',
    //     'AI/ML Engineer',
    //     'Cloud Architect',
    //     'Mobile App Developer',
    //     'Game Developer',
    //     'DevOps Engineer'
    //   ],
    //   salaryRange: '\$70,000 - \$150,000+',
    //   growth: '25% (Much faster than average)',
    //   duration: '4 years Bachelor\'s',
    //   prerequisites: ['Mathematics', 'Physics', 'Logical Thinking'],
    //   skills: [
    //     'Programming Languages (Python, Java, C++)',
    //     'Data Structures & Algorithms',
    //     'Database Management',
    //     'Web Development',
    //     'Problem Solving',
    //     'System Design'
    //   ],
    //   universities: [
    //     'MIT',
    //     'Stanford University',
    //     'Carnegie Mellon',
    //     'UC Berkeley',
    //     'Georgia Tech'
    //   ],
    //   workEnvironment: 'Tech companies, startups, government agencies, freelance',
    //   jobOutlook: 'Excellent - Technology continues to drive innovation across all industries',
    //   dayInLife: 'Design software solutions, write and test code, collaborate with teams, debug issues, attend meetings, continuous learning of new technologies.',
    // ),
    // FieldOfStudy(
    //   title: 'Medicine',
    //   description: 'Pursue a career in healthcare and patient care',
    //   icon: Icons.medical_services,
    //   color: Colors.red,
    //   opportunities: [
    //     'Physician',
    //     'Surgeon',
    //     'Medical Researcher',
    //     'Psychiatrist',
    //     'Pediatrician',
    //     'Cardiologist',
    //     'Emergency Medicine',
    //     'Pathologist'
    //   ],
    //   salaryRange: '\$200,000 - \$500,000+',
    //   growth: '16% (Much faster than average)',
    //   duration: '8+ years (4 years pre-med + 4 years medical school + residency)',
    //   prerequisites: ['Biology', 'Chemistry', 'Physics', 'Mathematics'],
    //   skills: [
    //     'Patient Communication',
    //     'Medical Knowledge',
    //     'Critical Thinking',
    //     'Manual Dexterity',
    //     'Empathy',
    //     'Decision Making Under Pressure'
    //   ],
    //   universities: [
    //     'Harvard Medical School',
    //     'Johns Hopkins',
    //     'Mayo Clinic School',
    //     'UCSF',
    //     'Washington University'
    //   ],
    //   workEnvironment: 'Hospitals, clinics, private practice, research institutions',
    //   jobOutlook: 'Excellent - Aging population increases demand for healthcare services',
    //   dayInLife: 'Examine patients, diagnose conditions, prescribe treatments, perform procedures, maintain medical records, collaborate with healthcare teams.',
    // ),
    // FieldOfStudy(
    //   title: 'Business Administration',
    //   description: 'Develop leadership and management skills',
    //   icon: Icons.business,
    //   color: Colors.green,
    //   opportunities: [
    //     'Business Analyst',
    //     'Marketing Manager',
    //     'Financial Advisor',
    //     'HR Manager',
    //     'Entrepreneur',
    //     'Project Manager',
    //     'Operations Manager',
    //     'Consultant'
    //   ],
    //   salaryRange: '\$60,000 - \$200,000+',
    //   growth: '8% (Faster than average)',
    //   duration: '4 years Bachelor\'s (MBA optional)',
    //   prerequisites: ['Mathematics', 'Economics', 'Communication Skills'],
    //   skills: [
    //     'Leadership',
    //     'Strategic Planning',
    //     'Financial Analysis',
    //     'Communication',
    //     'Negotiation',
    //     'Team Management'
    //   ],
    //   universities: [
    //     'Wharton (UPenn)',
    //     'Harvard Business School',
    //     'Stanford GSB',
    //     'MIT Sloan',
    //     'Northwestern Kellogg'
    //   ],
    //   workEnvironment: 'Corporations, consulting firms, startups, non-profits',
    //   jobOutlook: 'Good - Business skills are needed across all industries',
    //   dayInLife: 'Analyze business data, develop strategies, manage teams, attend meetings, create presentations, negotiate deals.',
    // ),
    // FieldOfStudy(
    //   title: 'Engineering',
    //   description: 'Design and build innovative solutions',
    //   icon: Icons.engineering,
    //   color: Colors.orange,
    //   opportunities: [
    //     'Mechanical Engineer',
    //     'Civil Engineer',
    //     'Electrical Engineer',
    //     'Aerospace Engineer',
    //     'Biomedical Engineer',
    //     'Chemical Engineer',
    //     'Environmental Engineer',
    //     'Software Engineer'
    //   ],
    //   salaryRange: '\$65,000 - \$180,000+',
    //   growth: '7% (As fast as average)',
    //   duration: '4 years Bachelor\'s',
    //   prerequisites: ['Mathematics', 'Physics', 'Chemistry'],
    //   skills: [
    //     'Problem Solving',
    //     'Mathematical Analysis',
    //     'Design Thinking',
    //     'Project Management',
    //     'Technical Communication',
    //     'CAD Software'
    //   ],
    //   universities: [
    //     'MIT',
    //     'Stanford',
    //     'UC Berkeley',
    //     'Georgia Tech',
    //     'Caltech'
    //   ],
    //   workEnvironment: 'Engineering firms, manufacturing, government, consulting',
    //   jobOutlook: 'Good - Infrastructure needs and technological advancement drive demand',
    //   dayInLife: 'Design solutions, perform calculations, test prototypes, collaborate with teams, review specifications, ensure safety standards.',
    // ),
    // FieldOfStudy(
    //   title: 'Psychology',
    //   description: 'Understand human behavior and mental processes',
    //   icon: Icons.psychology,
    //   color: Colors.purple,
    //   opportunities: [
    //     'Clinical Psychologist',
    //     'Counseling Psychologist',
    //     'School Psychologist',
    //     'Research Psychologist',
    //     'Industrial Psychologist',
    //     'Forensic Psychologist',
    //     'Health Psychologist',
    //     'Sports Psychologist'
    //   ],
    //   salaryRange: '\$50,000 - \$120,000+',
    //   growth: '14% (Much faster than average)',
    //   duration: '4 years Bachelor\'s + 2-6 years graduate study',
    //   prerequisites: ['Biology', 'Statistics', 'Social Sciences'],
    //   skills: [
    //     'Active Listening',
    //     'Empathy',
    //     'Critical Thinking',
    //     'Research Methods',
    //     'Communication',
    //     'Observation Skills'
    //   ],
    //   universities: [
    //     'Stanford University',
    //     'Harvard University',
    //     'UCLA',
    //     'Yale University',
    //     'University of Michigan'
    //   ],
    //   workEnvironment: 'Private practice, hospitals, schools, research institutions',
    //   jobOutlook: 'Excellent - Increased awareness of mental health importance',
    //   dayInLife: 'Conduct therapy sessions, assess patients, develop treatment plans, conduct research, write reports, collaborate with other professionals.',
    // ),
    // FieldOfStudy(
    //   title: 'Environmental Science',
    //   description: 'Study and protect our environment',
    //   icon: Icons.eco,
    //   color: Colors.teal,
    //   opportunities: [
    //     'Environmental Consultant',
    //     'Conservation Scientist',
    //     'Environmental Engineer',
    //     'Wildlife Biologist',
    //     'Climate Change Analyst',
    //     'Environmental Health Specialist',
    //     'Sustainability Coordinator',
    //     'Research Scientist'
    //   ],
    //   salaryRange: '\$45,000 - \$100,000+',
    //   growth: '11% (Much faster than average)',
    //   duration: '4 years Bachelor\'s',
    //   prerequisites: ['Biology', 'Chemistry', 'Earth Sciences', 'Mathematics'],
    //   skills: [
    //     'Data Analysis',
    //     'Field Research',
    //     'Environmental Monitoring',
    //     'Report Writing',
    //     'GIS Software',
    //     'Laboratory Skills'
    //   ],
    //   universities: [
    //     'UC Berkeley',
    //     'Stanford University',
    //     'Yale University',
    //     'Duke University',
    //     'University of Washington'
    //   ],
    //   workEnvironment: 'Government agencies, consulting firms, non-profits, research institutions',
    //   jobOutlook: 'Excellent - Growing environmental awareness and regulations',
    //   dayInLife: 'Collect environmental samples, analyze data, prepare reports, conduct field studies, advise on environmental policies.',
    // ),
  
  ];
  fetchFields() async {
    try {
      print('DEBUG: Starting to fetch fields from database...');
      final fieldsofStudy = await fieldOfStudyController.getFieldsOfStudy();
      print('DEBUG: Found ${fieldsofStudy.length} fields in database');

      // If no fields exist in database, populate with sample data
      if (fieldsofStudy.isEmpty) {
        print('DEBUG: Database is empty, creating sample fields...');
        await controller.createSampleFieldsOfStudy();
        // Fetch again after populating
        final updatedFields = await fieldOfStudyController.getFieldsOfStudy();
        print('DEBUG: After creating sample data, found ${updatedFields.length} fields');
        setState(() {
          this.fields = updatedFields;
          filteredFields = this.fields;
          print('DEBUG: Updated filteredFields with ${filteredFields.length} items');
        });
      } else {
        print('DEBUG: Using existing fields from database');
        setState(() {
          this.fields = fieldsofStudy;
          filteredFields = this.fields;
          print('DEBUG: Updated filteredFields with ${filteredFields.length} items');
        });
      }
    } catch (e) {
      print('DEBUG: Failed to fetch fields: $e');
    }
  }
  @override
  void initState() {
    super.initState();
    print('DEBUG: ExploreScreen initState called');
    fetchFields();
    filteredFields = fields; // Initialize with current fields (will be empty initially)
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _animationController.forward();
    
    _searchController.addListener(_filterFields);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _filterFields() {
    setState(() {
      filteredFields = fields.where((field) {
        return field.title.toLowerCase().contains(_searchController.text.toLowerCase()) ||
               field.description.toLowerCase().contains(_searchController.text.toLowerCase()) ||
               field.opportunities.any((opp) => opp.toLowerCase().contains(_searchController.text.toLowerCase()));
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200.0,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                '',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  shadows: [Shadow(offset: Offset(1, 1), blurRadius: 3, color: Colors.black45)],
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.blue.shade600,
                      Colors.purple.shade600,
                      Colors.orange.shade600,
                    ],
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Icons.school,
                    size: 80,
                    color: Colors.white70,
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Discover Your Future',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Explore different fields of study and their career opportunities',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search fields of study...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                },
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.grey[200],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Add debug button to manually populate database
                    if (fields.isEmpty)
                      ElevatedButton(
                        onPressed: () async {
                          print('DEBUG: Manual button pressed - creating sample data...');
                          await controller.createSampleFieldsOfStudy();
                          await fetchFields();
                        },
                        child: const Text('Create Sample Data'),
                      ),
                    // Always show refresh button for debugging
                 
                   
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Text(
                          'Fields of Study',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${filteredFields.length} results',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                return AnimatedContainer(
                  duration: Duration(milliseconds: 300 + (index * 100)),
                  curve: Curves.easeOutBack,
                  child: _buildFieldCard(filteredFields[index], index),
                );
              },
              childCount: filteredFields.length,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldCard(FieldOfStudy field, int index) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Hero(
        tag: 'field_${field.title}',
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 8,
          shadowColor: field.color.withOpacity(0.3),
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => FieldDetailScreen(field: field),
                ),
              );
            },
            borderRadius: BorderRadius.circular(20),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    field.color.withOpacity(0.1),
                    field.color.withOpacity(0.05),
                  ],
                ),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: field.color,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: field.color.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(field.icon, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              field.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              field.description,
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        color: field.color,
                        size: 16,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _buildQuickInfo(Icons.attach_money, field.salaryRange, field.color),
                      const SizedBox(width: 16),
                      _buildQuickInfo(Icons.trending_up, field.growth.split('(')[0], field.color),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: field.opportunities.take(4).map((opp) => 
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: field.color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: field.color.withOpacity(0.3)),
                        ),
                        child: Text(
                          opp,
                          style: TextStyle(
                            color: field.color,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ).toList()
                      ..add(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.grey.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.withOpacity(0.3)),
                          ),
                          child: Text(
                            '+${field.opportunities.length - 4} more',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickInfo(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class FieldDetailScreen extends StatefulWidget {
  final FieldOfStudy field;

  const FieldDetailScreen({super.key, required this.field});

  @override
  State<FieldDetailScreen> createState() => _FieldDetailScreenState();
}

class _FieldDetailScreenState extends State<FieldDetailScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _animationController;
  late List<Animation<Offset>> _slideAnimations;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _slideAnimations = List.generate(
      6,
      (index) => Tween<Offset>(
        begin: Offset(0, 0.5 + (index * 0.1)),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: Interval(
          index * 0.1,
          1.0,
          curve: Curves.easeOutBack,
        ),
      )),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              expandedHeight: 300.0,
              floating: false,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  widget.field.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    shadows: [Shadow(offset: Offset(1, 1), blurRadius: 3, color: Colors.black45)],
                  ),
                ),
                background: Hero(
                  tag: 'field_${widget.field.title}',
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          widget.field.color,
                          widget.field.color.withOpacity(0.7),
                        ],
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        widget.field.icon,
                        size: 100,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SliverPersistentHeader(
              delegate: _SliverAppBarDelegate(
                TabBar(
                  controller: _tabController,
                  labelColor: widget.field.color,
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: widget.field.color,
                  tabs: const [
                    Tab(text: 'Overview'),
                    Tab(text: 'Careers'),
                    Tab(text: 'Education'),
                    Tab(text: 'Outlook'),
                  ],
                ),
              ),
              pinned: true,
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildOverviewTab(),
            _buildCareersTab(),
            _buildEducationTab(),
            _buildOutlookTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SlideTransition(
            position: _slideAnimations[0],
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    widget.field.color.withOpacity(0.1),
                    widget.field.color.withOpacity(0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.description, color: widget.field.color),
                      const SizedBox(width: 8),
                      const Text(
                        'Description',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.field.description,
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          SlideTransition(
            position: _slideAnimations[1],
            child: _buildInfoCard(
              'Key Statistics',
              [
                _buildStatRow(Icons.attach_money, 'Salary Range', widget.field.salaryRange),
                _buildStatRow(Icons.trending_up, 'Job Growth', widget.field.growth),
                _buildStatRow(Icons.schedule, 'Study Duration', widget.field.duration),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SlideTransition(
            position: _slideAnimations[2],
            child: _buildInfoCard(
              'A Day in the Life',
              [
                Text(
                  widget.field.dayInLife,
                  style: const TextStyle(fontSize: 14, height: 1.6),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCareersTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SlideTransition(
            position: _slideAnimations[0],
            child: _buildInfoCard(
              'Career Opportunities',
              [
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: widget.field.opportunities.length,
                  itemBuilder: (context, index) {
                    return Container(
                      decoration: BoxDecoration(
                        color: widget.field.color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: widget.field.color.withOpacity(0.3)),
                      ),
                      child: Center(
                        child: Text(
                          widget.field.opportunities[index],
                          style: TextStyle(
                            color: widget.field.color,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SlideTransition(
            position: _slideAnimations[1],
            child: _buildInfoCard(
              'Required Skills',
              widget.field.skills.map((skill) => 
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: widget.field.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          skill,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),
              ).toList(),
            ),
          ),
          const SizedBox(height: 20),
          SlideTransition(
            position: _slideAnimations[2],
            child: _buildInfoCard(
              'Work Environment',
              [
                Text(
                  widget.field.workEnvironment,
                  style: const TextStyle(fontSize: 14, height: 1.6),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEducationTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SlideTransition(
            position: _slideAnimations[0],
            child: _buildInfoCard(
              'Study Duration',
              [
                Row(
                  children: [
                    Icon(Icons.schedule, color: widget.field.color),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.field.duration,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SlideTransition(
            position: _slideAnimations[1],
            child: _buildInfoCard(
              'Prerequisites',
              widget.field.prerequisites.map((prereq) => 
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: widget.field.color, size: 16),
                      const SizedBox(width: 12),
                      Text(
                        prereq,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ).toList(),
            ),
          ),
          const SizedBox(height: 20),
          SlideTransition(
            position: _slideAnimations[2],
            child: _buildInfoCard(
              'Top Universities',
              widget.field.universities.map((uni) => 
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: widget.field.color.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: widget.field.color.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.school, color: widget.field.color, size: 20),
                        const SizedBox(width: 12),
                        Text(
                          uni,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ),
              ).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutlookTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SlideTransition(
            position: _slideAnimations[0],
            child: _buildInfoCard(
              'Job Market Outlook',
              [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.trending_up, color: Colors.green),
                          const SizedBox(width: 8),
                          Text(
                            'Growth Rate: ${widget.field.growth}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.field.jobOutlook,
                        style: const TextStyle(fontSize: 14, height: 1.6),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SlideTransition(
            position: _slideAnimations[1],
            child: _buildInfoCard(
              'Salary Information',
              [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        widget.field.color.withOpacity(0.1),
                        widget.field.color.withOpacity(0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.attach_money,
                        color: widget.field.color,
                        size: 32,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Expected Salary Range',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.field.salaryRange,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: widget.field.color,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SlideTransition(
            position: _slideAnimations[2],
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: widget.field.color,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.rocket_launch,
                    color: Colors.white,
                    size: 32,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Ready to Start Your Journey?',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Take the first step towards your future career',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            // TODO: Implement find courses functionality
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Feature coming soon!'),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: widget.field.color,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text('Find Courses'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            // TODO: Implement connect with mentors functionality
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Feature coming soon!'),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.white),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text('Find Mentors'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: widget.field.color,
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildStatRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: widget.field.color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar);

  final TabBar _tabBar;

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.white,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}

