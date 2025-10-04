import 'package:flutter/material.dart';
import 'dart:async';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:nextstep/api/universities/controller.dart';

// Enhanced University Model
import 'package:nextstep/api/universities/model.dart';
import 'package:nextstep/screens/university_detail.dart';

class UniversitiesScreen extends StatefulWidget {
  static const routeName = '/universities';

  const UniversitiesScreen({super.key});

  @override
  State<UniversitiesScreen> createState() => _UniversitiesScreenState();
}

class _UniversitiesScreenState extends State<UniversitiesScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  final List<University> _universities = [];
  final List<University> _filteredUniversities = [];
  bool _isLoading = false;
  String _error = '';
  
  final TextEditingController _searchController = TextEditingController();
  String _selectedType = 'All';
  String _selectedCountry = 'All';
  RangeValues _tuitionRange = const RangeValues(0, 60000);
  double _minRating = 0;
  String _sortBy = 'Ranking';
final UniversityController _universityController = UniversityController();
  late final Future<List<University>> _universitiesFuture;  // Changed this line
    
  final List<String> _types = ['All', 'Public', 'Private', 'Community'];
  final List<String> _countries = ['All', 'USA', 'UK', 'Canada', 'Australia', 'Germany'];
  final List<String> _sortOptions = ['Ranking', 'Tuition (Low to High)', 'Tuition (High to Low)', 'Rating', 'Name'];

  // Enhanced dummy data with comprehensive information
  final List<University> _allUniversities = [
    University(
      id: '1',
      uid: '',
      name: 'Harvard University',
      location: 'Cambridge, Massachusetts',
      country: 'USA',
      state: 'Massachusetts',
      tuition: 54269,
      rating: 4.8,
      ranking: 1,
      type: 'Private',
      studentCount: 23731,
      acceptanceRate: 0.05,
      website: 'https://harvard.edu',
      description: 'Harvard University is a private Ivy League research university in Cambridge, Massachusetts. Established in 1636, Harvard is the oldest higher education institution in the United States.',
      imageUrl: '',
      requirements: [
        'SAT: 1460-1570 or ACT: 33-35',
        'GPA: 4.0+ recommended',
        'Common Application',
        '2 Teacher Recommendations',
        'Harvard Supplement Essays',
        'Interview (by invitation)',
      ],
      scholarships: [
        Scholarship(name: 'Harvard Grant', type: 'Need-based', amount: 55000, eligibility: 'Family income <65,000', deadline: 'March 1'),
        Scholarship(name: 'Merit Scholarship', type: 'Merit-based', amount: 25000, eligibility: 'Top 5% of class', deadline: 'January 1'),
      ],
      deadlines: [
        Deadline(name: 'Early Action', date: 'November 1', type: 'EA', isPriority: true),
        Deadline(name: 'Regular Decision', date: 'January 1', type: 'RD', isPriority: false),
      ],
      programs: ['Medicine', 'Law', 'Business', 'Computer Science', 'Liberal Arts', 'Engineering'],
      facilities: ['Research Labs', 'Medical Center', 'Athletic Complex', 'Libraries', 'Art Museums'],
      notableAlumni: ['Barack Obama', 'John F. Kennedy', 'Mark Zuckerberg', 'Bill Gates'],
      stats: {
        'Faculty-Student Ratio': '1:7',
        'Graduation Rate': '97%',
        'Employment Rate': '89%',
        'Average Salary': '\$95,000',
      },
      campusInfo: CampusInfo(
        size: '209 acres',
        setting: 'Urban',
        housing: {'On-campus': 98, 'Off-campus': 2},
        clubs: ['Debate Team', 'Drama Club', 'Research Society', 'Sports Teams'],
        athletics: {'Division': 'NCAA Division I', 'Teams': '42'},
      ),
    ),
    University(
      id: '2',
      uid: '',
      name: 'Stanford University',
      location: 'Stanford, California',
      country: 'USA',
      state: 'California',
      tuition: 56169,
      rating: 4.7,
      ranking: 2,
      type: 'Private',
      studentCount: 17249,
      acceptanceRate: 0.04,
      website: 'https://stanford.edu',
      description: 'Stanford University is a private research university in Stanford, California. Known for its entrepreneurship and innovation, especially in technology.',
      imageUrl: '',
      requirements: [
        'SAT: 1470-1570 or ACT: 32-35',
        'GPA: 3.95+ recommended',
        'Common Application',
        'Stanford Questions',
        '2-3 Teacher Recommendations',
      ],
      scholarships: [
        Scholarship(name: 'Stanford Grant', type: 'Need-based', amount: 50000, eligibility: 'Family income <125,000', deadline: 'February 15'),
        Scholarship(name: 'Knight-Hennessy Scholars', type: 'Merit-based', amount: 75000, eligibility: 'Graduate students', deadline: 'October 6'),
      ],
      deadlines: [
        Deadline(name: 'Restrictive Early Action', date: 'November 1', type: 'REA', isPriority: true),
        Deadline(name: 'Regular Decision', date: 'January 2', type: 'RD', isPriority: false),
      ],
      programs: ['Engineering', 'Computer Science', 'Business', 'Medicine', 'Liberal Arts', 'Earth Sciences'],
      facilities: ['Silicon Valley Location', 'Research Parks', 'Medical Center', 'Innovation Labs', 'Art Galleries'],
      notableAlumni: ['Elon Musk', 'Sergey Brin', 'Larry Page', 'Reed Hastings'],
      stats: {
        'Faculty-Student Ratio': '1:5',
        'Graduation Rate': '94%',
        'Employment Rate': '92%',
        'Average Salary': '\$105,000',
      },
      campusInfo: CampusInfo(
        size: '8,180 acres',
        setting: 'Suburban',
        housing: {'On-campus': 89, 'Off-campus': 11},
        clubs: ['Entrepreneurship Club', 'AI Society', 'Design Thinking', 'Venture Capital'],
        athletics: {'Division': 'NCAA Division I', 'Teams': '36'},
      ),
    ),
    University(
      id: '3',
      uid: '',
      name: 'MIT',
      location: 'Cambridge, Massachusetts',
      country: 'USA',
      state: 'Massachusetts',
      tuition: 53790,
      rating: 4.7,
      ranking: 3,
      type: 'Private',
      studentCount: 11934,
      acceptanceRate: 0.07,
      website: 'https://mit.edu',
      description: 'MIT is a private research university known for its cutting-edge research and innovation in science, technology, engineering, and mathematics.',
      imageUrl: '',
      requirements: [
        'SAT: 1510-1570 or ACT: 34-36',
        'SAT Subject Tests recommended',
        'MIT Application',
        'Maker Portfolio (optional)',
        'Interview',
      ],
      scholarships: [
        Scholarship(name: 'MIT Need-based Aid', type: 'Need-based', amount: 48000, eligibility: 'Family income <90,000', deadline: 'February 15'),
        Scholarship(name: 'Research Scholarship', type: 'Merit-based', amount: 30000, eligibility: 'Research excellence', deadline: 'January 1'),
      ],
      deadlines: [
        Deadline(name: 'Early Action', date: 'November 1', type: 'EA', isPriority: true),
        Deadline(name: 'Regular Decision', date: 'January 1', type: 'RD', isPriority: false),
      ],
      programs: ['Engineering', 'Computer Science', 'Physics', 'Mathematics', 'Economics', 'Architecture'],
      facilities: ['Research Labs', 'Media Lab', 'Nuclear Reactor', 'Wind Tunnel', 'Fabrication Labs'],
      notableAlumni: ['Kofi Annan', 'Buzz Aldrin', 'Amar Bose', 'Drew Houston'],
      stats: {
        'Faculty-Student Ratio': '1:3',
        'Graduation Rate': '93%',
        'Employment Rate': '90%',
        'Average Salary': '\$110,000',
      },
      campusInfo: CampusInfo(
        size: '168 acres',
        setting: 'Urban',
        housing: {'On-campus': 93, 'Off-campus': 7},
        clubs: ['Robotics Team', 'Hacking Club', 'Innovation Lab', 'Tech Review'],
        athletics: {'Division': 'NCAA Division III', 'Teams': '33'},
      ),
    ),
    University(
      id: '4',
      uid: '',
      name: 'University of California, Berkeley',
      location: 'Berkeley, California',
      country: 'USA',
      state: 'California',
      tuition: 14312,
      rating: 4.5,
      ranking: 22,
      type: 'Public',
      studentCount: 45057,
      acceptanceRate: 0.17,
      website: 'https://berkeley.edu',
      description: 'UC Berkeley is a public research university and the flagship institution of the University of California system.',
      imageUrl: '',
      requirements: [
        'SAT: 1330-1520 or ACT: 30-35',
        'UC Application',
        'Personal Insight Questions',
        'A-G Subject Requirements',
      ],
      scholarships: [
        Scholarship(name: 'Cal Grant', type: 'Need-based', amount: 12570, eligibility: 'California residents', deadline: 'March 2'),
        Scholarship(name: 'Regents\' Scholarship', type: 'Merit-based', amount: 25000, eligibility: 'Top academics', deadline: 'November 30'),
      ],
      deadlines: [
        Deadline(name: 'UC Application', date: 'November 30', type: 'RD', isPriority: true),
      ],
      programs: ['Engineering', 'Business', 'Computer Science', 'Liberal Arts', 'Sciences', 'Public Policy'],
      facilities: ['Research Libraries', 'Lawrence Berkeley Lab', 'Botanical Garden', 'Art Museum'],
      notableAlumni: ['Steve Wozniak', 'Eric Schmidt', 'Robert McNamara', 'Gregory Peck'],
      stats: {
        'Faculty-Student Ratio': '1:19',
        'Graduation Rate': '91%',
        'Employment Rate': '85%',
        'Average Salary': '\$75,000',
      },
      campusInfo: CampusInfo(
        size: '1,232 acres',
        setting: 'Urban',
        housing: {'On-campus': 25, 'Off-campus': 75},
        clubs: ['Academic Societies', 'Greek Life', 'Cultural Organizations', 'Sports Clubs'],
        athletics: {'Division': 'NCAA Division I', 'Teams': '30'},
      ),
    ),
    University(
      id: '5',
      uid: '',
      name: 'University of Oxford',
      location: 'Oxford, England',
      country: 'UK',
      state: 'England',
      tuition: 39000,
      rating: 4.6,
      ranking: 5,
      type: 'Public',
      studentCount: 24515,
      acceptanceRate: 0.18,
      website: 'https://ox.ac.uk',
      description: 'The University of Oxford is a collegiate research university in Oxford, England, and the oldest university in the English-speaking world.',
      imageUrl: '',
      requirements: [
        'A-levels: AAA-A*A*A*',
        'UCAS Application',
        'Oxford Application Form',
        'Admissions Test (varies by subject)',
        'Interview',
      ],
      scholarships: [
        Scholarship(name: 'Oxford Bursary', type: 'Need-based', amount: 15000, eligibility: 'Household income <£27,500', deadline: 'April 1'),
        Scholarship(name: 'Rhodes Scholarship', type: 'Merit-based', amount: 60000, eligibility: 'International students', deadline: 'October 1'),
      ],
      deadlines: [
        Deadline(name: 'UCAS Deadline', date: 'October 15', type: 'RD', isPriority: true),
        Deadline(name: 'Oxford Deadline', date: 'October 15', type: 'RD', isPriority: true),
      ],
      programs: ['Philosophy Politics Economics', 'Medicine', 'Law', 'Engineering', 'Mathematics', 'History'],
      facilities: ['Bodleian Library', 'Museums', 'Research Labs', 'Historic Colleges', 'Botanical Garden'],
      notableAlumni: ['Stephen Hawking', 'Tony Blair', 'David Cameron', 'J.R.R. Tolkien'],
      stats: {
        'Faculty-Student Ratio': '1:11',
        'Graduation Rate': '95%',
        'Employment Rate': '87%',
        'Average Salary': '£65,000',
      },
      campusInfo: CampusInfo(
        size: 'City-wide',
        setting: 'Historic City',
        housing: {'College accommodation': 95, 'Private': 5},
        clubs: ['Oxford Union', 'Rowing Clubs', 'Academic Societies', 'Drama Society'],
        athletics: {'Level': 'Collegiate', 'Sports': 'Traditional & Modern'},
      ),
    ),
    University(
      id: '6',
      uid: '',
      name: 'University of Toronto',
      location: 'Toronto, Ontario',
      country: 'Canada',
      state: 'Ontario',
      tuition: 25000,
      rating: 4.4,
      ranking: 18,
      type: 'Public',
      studentCount: 97116,
      acceptanceRate: 0.43,
      website: 'https://utoronto.ca',
      description: 'The University of Toronto is a public research university in Toronto, Ontario, Canada, founded in 1827.',
      imageUrl: '',
      requirements: [
        'High School Diploma',
        'English Proficiency (IELTS/TOEFL)',
        'Subject-specific requirements',
        'Supplementary Applications (some programs)',
      ],
      scholarships: [
        Scholarship(name: 'Lester B. Pearson Scholarship', type: 'Merit-based', amount: 50000, eligibility: 'International students', deadline: 'January 15'),
        Scholarship(name: 'University of Toronto Scholars', type: 'Merit-based', amount: 8000, eligibility: 'High academic achievement', deadline: 'February 1'),
      ],
      deadlines: [
        Deadline(name: 'Most Programs', date: 'January 13', type: 'RD', isPriority: true),
        Deadline(name: 'Rotman Commerce', date: 'January 13', type: 'RD', isPriority: true),
      ],
      programs: ['Medicine', 'Engineering', 'Business', 'Computer Science', 'Arts & Science', 'Law'],
      facilities: ['Research Hospitals', 'Libraries', 'Innovation Labs', 'Museums', 'Athletic Centers'],
      notableAlumni: ['Lester B. Pearson', 'Margaret Atwood', 'Donald Sutherland', 'Roberta Bondar'],
      stats: {
        'Faculty-Student Ratio': '1:18',
        'Graduation Rate': '83%',
        'Employment Rate': '82%',
        'Average Salary': 'CAD 65,000',
      },
      campusInfo: CampusInfo(
        size: '714 acres',
        setting: 'Urban',
        housing: {'On-campus': 15, 'Off-campus': 85},
        clubs: ['Cultural Associations', 'Academic Clubs', 'Sports Teams', 'Volunteer Organizations'],
        athletics: {'Level': 'U Sports', 'Teams': '44'},
      ),
    ),
  ];


  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    _fetchUniversities();
    _searchController.addListener(_filterUniversities);
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchUniversities() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = '';
    });

    // Simulate API call
    //await Future.delayed(const Duration(milliseconds: 800));
    _universitiesFuture = _universityController.getAllUniversities();
    final universities = await _universitiesFuture;

    if (!mounted) return;
    setState(() {
      _universities.clear();
      _universities.addAll(universities);
      _isLoading = false;
    });
    
    _filterUniversities();
  }

  void _filterUniversities() {
    final query = _searchController.text.toLowerCase();
    
    setState(() {
      _filteredUniversities.clear();
      _filteredUniversities.addAll(_universities.where((uni) {
        final matchesSearch = query.isEmpty ||
            uni.name.toLowerCase().contains(query) ||
            uni.location.toLowerCase().contains(query) ||
            uni.programs.any((program) => program.toLowerCase().contains(query));
        
        final matchesType = _selectedType == 'All' || uni.type == _selectedType;
        final matchesCountry = _selectedCountry == 'All' || uni.country == _selectedCountry;
        final matchesTuition = uni.tuition >= _tuitionRange.start && uni.tuition <= _tuitionRange.end;
        final matchesRating = uni.rating >= _minRating;
        
        return matchesSearch && matchesType && matchesCountry && matchesTuition && matchesRating;
      }));
      
      // Sort universities
      _sortUniversities();
    });
  }

  void _sortUniversities() {
    switch (_sortBy) {
      case 'Ranking':
        _filteredUniversities.sort((a, b) => a.ranking.compareTo(b.ranking));
        break;
      case 'Tuition (Low to High)':
        _filteredUniversities.sort((a, b) => a.tuition.compareTo(b.tuition));
        break;
      case 'Tuition (High to Low)':
        _filteredUniversities.sort((a, b) => b.tuition.compareTo(a.tuition));
        break;
      case 'Rating':
        _filteredUniversities.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'Name':
        _filteredUniversities.sort((a, b) => a.name.compareTo(b.name));
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                children: [
                  _buildSearchAndFilters(),
                  _buildQuickStats(),
                ],
              ),
            ),
          ),
          _buildUniversitiesList(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAdvancedFilters,
        icon: const Icon(Icons.tune),
        label: const Text('Filters'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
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
                Colors.indigo.shade600,
                Colors.blue.shade600,
                Colors.cyan.shade600,
              ],
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                Icon(
                  Icons.account_balance,
                  size: 80,
                  color: Colors.white.withOpacity(0.8),
                ),
                const SizedBox(height: 8),
                Text(
                  'Find Your Dream University',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search universities, programs, locations...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _filterUniversities();
                      },
                    )
                  : null,
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildFilterChip(
                  'Type: $_selectedType',
                  () => _showTypeFilter(),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildFilterChip(
                  'Country: $_selectedCountry',
                  () => _showCountryFilter(),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildFilterChip(
                  'Sort: $_sortBy',
                  () => _showSortOptions(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.blue.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.arrow_drop_down, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats() {
    final totalUnis = _filteredUniversities.length;
    final avgTuition = totalUnis > 0 
        ? _filteredUniversities.map((u) => u.tuition).reduce((a, b) => a + b) / totalUnis
        : 0;
    final topRated = totalUnis > 0 
        ? _filteredUniversities.map((u) => u.rating).reduce((a, b) => a > b ? a : b)
        : 0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.teal.shade400, Colors.cyan.shade400],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildStatItem(
              Icons.school,
              totalUnis.toString(),
              'Universities',
            ),
          ),
          Expanded(
            child: _buildStatItem(
              Icons.attach_money,
              '\$${(avgTuition / 1000).toStringAsFixed(0)}K',
              'Avg Tuition',
            ),
          ),
          Expanded(
            child: _buildStatItem(
              Icons.star,
              topRated.toStringAsFixed(1),
              'Top Rating',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildUniversitiesList() {
    if (_isLoading) {
      return const SliverFillRemaining(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error.isNotEmpty) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
              const SizedBox(height: 16),
              Text(_error, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _fetchUniversities,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_filteredUniversities.isEmpty) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.search_off, size: 80, color: Colors.grey[400]),
              const SizedBox(height: 16),
              const Text(
                'No universities found',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Text(
                'Try adjusting your search filters',
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() {
                    _selectedType = 'All';
                    _selectedCountry = 'All';
                    _tuitionRange = const RangeValues(0, 60000);
                    _minRating = 0;
                  });
                  _filterUniversities();
                },
                child: const Text('Clear Filters'),
              ),
            ],
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            return _buildUniversityCard(_filteredUniversities[index], index);
          },
          childCount: _filteredUniversities.length,
        ),
      ),
    );
  }

  Widget _buildUniversityCard(University university, int index) {
    return Hero(
      tag: 'university_${university.id}',
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 8,
          shadowColor: Colors.blue.withOpacity(0.2),
          child: InkWell(
            onTap: () => _navigateToDetail(university),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: _getUniversityGradient(index),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildUniversityHeader(university),
                    const SizedBox(height: 16),
                    _buildUniversityInfo(university),
                    const SizedBox(height: 16),
                    _buildUniversityStats(university),
                    const SizedBox(height: 12),
                    _buildActionButtons(university),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUniversityHeader(University university) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            Icons.account_balance,
            color: university.type == 'Private' ? Colors.purple : 
                   university.type == 'Public' ? Colors.blue : Colors.green,
            size: 24,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      university.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.white,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '#${university.ranking}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.location_on, color: Colors.white70, size: 16),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      university.location,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    children: [
                      Icon(Icons.star, color: Colors.amber, size: 16),
                      const SizedBox(width: 2),
                      Text(
                        university.rating.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 18),
      ],
    );
  }

  Widget _buildUniversityInfo(University university) {
    return Column(
      children: [
        _buildInfoRow(
          Icons.attach_money,
          'Tuition',
          '${(university.tuition / 1000).toStringAsFixed(0)}K/year',
        ),
        const SizedBox(height: 8),
        _buildInfoRow(
          Icons.people,
          'Students',
          '${(university.studentCount / 1000).toStringAsFixed(1)}K',
        ),
        const SizedBox(height: 8),
        _buildInfoRow(
          Icons.analytics,
          'Acceptance Rate',
          '${(university.acceptanceRate * 100).toStringAsFixed(1)}%',
        ),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.white70, size: 18),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildUniversityStats(University university) {
    return Row(
      children: [
        Expanded(
          child: _buildStatChip(
            university.type,
            university.type == 'Private' ? Colors.purple : 
            university.type == 'Public' ? Colors.blue : Colors.green,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatChip(
            '${university.programs.length} Programs',
            Colors.orange,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatChip(
            '${university.scholarships.length} Scholarships',
            Colors.teal,
          ),
        ),
      ],
    );
  }

  Widget _buildStatChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
        textAlign: TextAlign.center,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildActionButtons(University university) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _navigateToDetail(university),
            icon: const Icon(Icons.info, size: 16),
            label: const Text('Details', style: TextStyle(fontSize: 12)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.9),
              foregroundColor: Colors.blue[700],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(vertical: 8),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _addToFavorites(university),
            icon: const Icon(Icons.bookmark_border, size: 16),
            label: const Text('Save', style: TextStyle(fontSize: 12)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.white70),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(vertical: 8),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: IconButton(
            onPressed: () => _shareUniversity(university),
            icon: const Icon(Icons.share, color: Colors.white, size: 18),
            padding: const EdgeInsets.all(8),
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          ),
        ),
      ],
    );
  }

  List<Color> _getUniversityGradient(int index) {
    final gradients = [
      [Colors.blue.shade600, Colors.indigo.shade600],
      [Colors.purple.shade600, Colors.pink.shade600],
      [Colors.teal.shade600, Colors.cyan.shade600],
      [Colors.orange.shade600, Colors.red.shade600],
      [Colors.green.shade600, Colors.lightGreen.shade600],
      [Colors.indigo.shade600, Colors.purple.shade600],
    ];
    return gradients[index % gradients.length];
  }

  // Filter and action methods
  void _showAdvancedFilters() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Advanced Filters',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTuitionRangeFilter(),
                      const SizedBox(height: 20),
                      _buildRatingFilter(),
                      const SizedBox(height: 20),
                      _buildTypeFilter(),
                      const SizedBox(height: 20),
                      _buildCountryFilter(),
                      const SizedBox(height: 30),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                setState(() {
                                  _tuitionRange = const RangeValues(0, 60000);
                                  _minRating = 0;
                                  _selectedType = 'All';
                                  _selectedCountry = 'All';
                                });
                                _filterUniversities();
                              },
                              child: const Text('Reset'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context);
                                _filterUniversities();
                              },
                              child: const Text('Apply Filters'),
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
        ),
      ),
    );
  }

  Widget _buildTuitionRangeFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tuition Range',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Text(
          '\${(_tuitionRange.start / 1000).toStringAsFixed(0)}K - \${(_tuitionRange.end / 1000).toStringAsFixed(0)}K',
          style: const TextStyle(fontSize: 16, color: Colors.blue),
        ),
        RangeSlider(
          values: _tuitionRange,
          min: 0,
          max: 60000,
          divisions: 60,
          labels: RangeLabels(
            '\${(_tuitionRange.start / 1000).toStringAsFixed(0)}K',
            '\${(_tuitionRange.end / 1000).toStringAsFixed(0)}K',
          ),
          onChanged: (RangeValues values) {
            setState(() {
              _tuitionRange = values;
            });
          },
        ),
      ],
    );
  }

  Widget _buildRatingFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Minimum Rating',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Text(
              _minRating.toStringAsFixed(1),
              style: const TextStyle(fontSize: 16, color: Colors.blue),
            ),
            const SizedBox(width: 8),
            Row(
              children: List.generate(5, (index) {
                return Icon(
                  index < _minRating ? Icons.star : Icons.star_border,
                  color: Colors.amber,
                  size: 20,
                );
              }),
            ),
          ],
        ),
        Slider(
          value: _minRating,
          min: 0,
          max: 5,
          divisions: 50,
          onChanged: (double value) {
            setState(() {
              _minRating = value;
            });
          },
        ),
      ],
    );
  }

  Widget _buildTypeFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'University Type',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: _types.map((type) => FilterChip(
            label: Text(type),
            selected: _selectedType == type,
            onSelected: (selected) {
              setState(() {
                _selectedType = type;
              });
            },
          )).toList(),
        ),
      ],
    );
  }

  Widget _buildCountryFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Country',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: _countries.map((country) => FilterChip(
            label: Text(country),
            selected: _selectedCountry == country,
            onSelected: (selected) {
              setState(() {
                _selectedCountry = country;
              });
            },
          )).toList(),
        ),
      ],
    );
  }

  void _showTypeFilter() {
    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Select Type'),
        children: _types.map((type) => SimpleDialogOption(
          onPressed: () {
            setState(() {
              _selectedType = type;
            });
            Navigator.pop(context);
            _filterUniversities();
          },
          child: Text(type),
        )).toList(),
      ),
    );
  }

  void _showCountryFilter() {
    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Select Country'),
        children: _countries.map((country) => SimpleDialogOption(
          onPressed: () {
            setState(() {
              _selectedCountry = country;
            });
            Navigator.pop(context);
            _filterUniversities();
          },
          child: Text(country),
        )).toList(),
      ),
    );
  }

  void _showSortOptions() {
    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Sort By'),
        children: _sortOptions.map((option) => SimpleDialogOption(
          onPressed: () {
            setState(() {
              _sortBy = option;
            });
            Navigator.pop(context);
            _filterUniversities();
          },
          child: Text(option),
        )).toList(),
      ),
    );
  }

  void _navigateToDetail(University university) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => UniversityDetailScreen(university: university),
      ),
    );
  }

  void _addToFavorites(University university) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${university.name} added to favorites!'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {},
        ),
      ),
    );
  }

  void _shareUniversity(University university) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sharing ${university.name}...'),
      ),
    );
  }
}

