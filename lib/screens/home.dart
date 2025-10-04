import 'package:flutter/material.dart';
import 'package:logger/web.dart';
import 'package:nextstep/screens/admin/manage_universities_screen.dart';
import 'package:nextstep/screens/admin/manage_users_screen.dart';
import 'package:nextstep/screens/ai_chat_screen.dart';
import 'package:nextstep/screens/mannageUniverityProfile.dart';
import 'package:nextstep/screens/school_admin/admission_requests_screen.dart';
import 'package:nextstep/ui/widgets/visitordashboard.dart';
import 'dart:math' as math;
import 'package:provider/provider.dart';
import 'package:nextstep/api/user_db/user_controller.dart';
import 'package:nextstep/ui/entry_point.dart';
import 'package:nextstep/api/user_db/user_class.dart' as user_db;
import 'package:nextstep/ui/widgets/enhanceUniversityCard.dart';
import 'package:nextstep/api/universities/model.dart';


// Import the universities screen
import 'universities.dart';

// Enum to define user roles for clarity and type safety

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  static const routeName = '/home';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int _selectedIndex = 0;
  final ScrollController _scrollController = ScrollController();
  
  // Animation controllers for enhanced interactions
  late AnimationController _pulseController;
  late AnimationController _floatingController;
  late AnimationController _staggerController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _floatingAnimation;

  late UserRole _currentUserRole;
  late user_db.User? _currentUser;
   UserController? _userController;

  @override
  void initState() {
    super.initState();
    
    // Initialize animation controllers first
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    
    _floatingController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);
    
    _staggerController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    
    _floatingAnimation = Tween<double>(begin: -2.0, end: 2.0).animate(
      CurvedAnimation(parent: _floatingController, curve: Curves.easeInOut),
    );
    
    _staggerController.forward();
  }

  UserRole _getUserRoleFromString(String? role) {
    if (role == null) return UserRole.visitor;
    switch (role.toLowerCase()) {
      case 'admin':
        return UserRole.sysAdmin;
      case 'school_admin':
        return UserRole.schoolAdmin;
      case 'student':
        return UserRole.student;
      default:
        return UserRole.visitor;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _userController = Provider.of<UserController>(context, listen: true);
    _updateUserFromController();
  }

  void _updateUserFromController() {
    final user = _userController?.currentUser;
    if (user != null) {
      setState(() {
        _currentUser = user;
        _currentUserRole = _getUserRoleFromString(user.role);
      });
    } else {
      setState(() {
        _currentUser = null;
        _currentUserRole = UserRole.visitor;
      });
    }
  }

  // Enhanced mock data with more visual elements
  List<Map<String, dynamic>> get _quickActions => [
    {
      'icon': Icons.school_rounded, 
      'label': 'Find Universities', 
      'color': Colors.blue, 
      'gradient': [Colors.blue, Colors.cyan], 
      'route': UniversitiesScreen.routeName,
    },
    {'icon': Icons.timeline_rounded, 'label': 'Career Paths', 'color': Colors.green, 'gradient': [Colors.green, Colors.teal], 'route': '/careers'},
    {'icon': Icons.bookmark_rounded, 'label': 'Saved Items', 'color': Colors.purple, 'gradient': [Colors.purple, Colors.deepPurple], 'route': '/saved'},
    {'icon': Icons.psychology_rounded, 'label': 'AI Guidance', 'color': Colors.orange, 'gradient': [Colors.orange, Colors.deepOrange], 'route': '/ai'},
  ];

  final List<University> _recommendedUniversities = [
    University(id: '1',uid: '', name: 'Tech University', location: 'San Francisco, CA', rating: 4.8, studentCount: 25000, imageUrl: '🏫', country: 'USA', state: 'CA', tuition: 11113, requirements: ['requirements'], scholarships: [Scholarship(name: 'name', type: 'type', amount: 8998, eligibility: 'eligibility', deadline: 'deadline')], deadlines: [Deadline(name: 'name', type: 'type', date: 'date', isPriority: true)], ranking: 1, type: 'type', programs: [], acceptanceRate: 0.7, website: '', description: '', facilities: [], stats: {}, notableAlumni: [], campusInfo: CampusInfo(size: '', setting: '', housing: {}, clubs: [], athletics: {})),
    University(id: '2',uid: '', name: 'State College', location: 'New York, NY', rating: 4.5, studentCount: 30000, imageUrl: '🎓', country: 'USA', state: 'NY', tuition: 40000, requirements: ['requirements'], scholarships: [Scholarship(name: 'name', type: 'type', amount: 8998, eligibility: 'eligibility', deadline: 'deadline')], deadlines: [Deadline(name: 'name', type: 'type', date: 'date', isPriority: true)], ranking: 2, type: 'type', programs: [], acceptanceRate: 0.8, website: '', description: '', facilities: [], stats: {}, notableAlumni: [], campusInfo: CampusInfo(size: '', setting: '', housing: {}, clubs: [], athletics: {})),
    University(id: '3',uid: '', name: 'Innovation Institute', location: 'Boston, MA', rating: 4.9, studentCount: 15000, imageUrl: '🔬', country: 'USA', state: 'MA', tuition: 30000, requirements: ['requirements'], scholarships: [Scholarship(name: 'name', type: 'type', amount: 8998, eligibility: 'eligibility', deadline: 'deadline')], deadlines: [Deadline(name: 'name', type: 'type', date: 'date', isPriority: true)], ranking: 3, type: 'type', programs: [], acceptanceRate: 0.9, website: '', description: '', facilities: [], stats: {}, notableAlumni: [], campusInfo: CampusInfo(size: '', setting: '', housing: {}, clubs: [], athletics: {})),
  ];

  final List<Map<String, dynamic>> _upcomingDeadlines = [
    {'university': 'Tech University', 'program': 'Computer Science', 'deadline': '2025-12-15', 'daysLeft': 21, 'priority': 'high'},
    {'university': 'State College', 'program': 'Business Administration', 'deadline': '2026-01-10', 'daysLeft': 47, 'priority': 'medium'},
    {'university': 'Innovation Institute', 'program': 'Data Science', 'deadline': '2025-12-28', 'daysLeft': 34, 'priority': 'low'},
  ];

  Future<void> _onRefresh() async {
    await Future.delayed(const Duration(seconds: 1));
    // Add haptic feedback
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.refresh, color: Colors.white),
              SizedBox(width: 8),
              Text('Data refreshed!'),
            ],
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _pulseController.dispose();
    _floatingController.dispose();
    _staggerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Enhanced role switcher with better styling
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              expandedHeight: 120,
              pinned: true,
              floating: true,
              forceElevated: innerBoxIsScrolled,
              flexibleSpace: FlexibleSpaceBar(
                title: AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _currentUserRole == UserRole.visitor ? _pulseAnimation.value : 1.0,
                      child: Text(
                        'Hello, ${_currentUser?.name} 👋',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    );
                  },
                ),
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: _getGradientColorsForRole(),
                    ),
                  ),
                ),
              ),
              actions: [
                if (_currentUserRole != UserRole.visitor)
                  AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _pulseAnimation.value * 0.1 + 0.95,
                        child: IconButton(
                          icon: Stack(
                            children: [
                              const Icon(Icons.notifications_none_rounded),
                              Positioned(
                                right: 0,
                                top: 0,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          onPressed: () {},
                        ),
                      );
                    },
                  ),
              ],
            ),
          ];
        },
        body: _buildDashboardForRole(),
      ),
      floatingActionButton: _currentUserRole == UserRole.student 
          ? AnimatedBuilder(
              animation: _floatingAnimation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _floatingAnimation.value),
                  child: FloatingActionButton.extended(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AIChatScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.auto_awesome),
                    label: const Text('AI Assistant'),
                    backgroundColor: Colors.deepPurple,
                  ),
                );
              },
            )
          : null,
    );
  }

  List<Color> _getGradientColorsForRole() {
    switch (_currentUserRole) {
      case UserRole.student:
        return [Colors.blue, Colors.purple];
      case UserRole.visitor:
        return [Colors.orange, Colors.pink];
      case UserRole.schoolAdmin:
        return [Colors.green, Colors.teal];
      case UserRole.sysAdmin:
        return [Colors.red, Colors.deepOrange];
      default:
        return [Colors.grey, Colors.blueGrey];
    }
  }

  Widget _buildDashboardForRole() {
    return Column(
      children: [
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            transitionBuilder: (child, animation) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(1.0, 0.0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              );
            },
            child: _getDashboardForRole(),
          ),
        ),
      ],
    );
  }

  Widget _getDashboardForRole() {
    switch (_currentUserRole) {
      case UserRole.student:
        return _buildStudentDashboard();
      case UserRole.visitor:
        return buildVisitorDashboard(staggerController: _staggerController, recommendedUniversities: _recommendedUniversities, currentUserRole: _currentUserRole);
      case UserRole.schoolAdmin:
        return _buildSchoolAdminDashboard();
      case UserRole.sysAdmin:
        return _buildSysAdminDashboard();
      default:
        return buildVisitorDashboard(staggerController: _staggerController, recommendedUniversities: _recommendedUniversities, currentUserRole: _currentUserRole);
    }
  }

  Widget _buildStudentDashboard() {
    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildAnimatedSectionHeader('Quick Actions', Icons.flash_on),
          const SizedBox(height: 16),
          _buildEnhancedQuickActions(),
          const SizedBox(height: 32),
          _buildAnimatedSectionHeader('Recommended for You', Icons.auto_awesome),
          const SizedBox(height: 16),
          buildEnhancedUniversityCards(staggerController: _staggerController, recommendedUniversities: _recommendedUniversities, floatingAnimation: _floatingAnimation, floatingController: _floatingController),
          const SizedBox(height: 32),
          _buildAnimatedSectionHeader('Upcoming Deadlines', Icons.schedule),
          const SizedBox(height: 16),
          ..._buildEnhancedDeadlineCards(),
          const SizedBox(height: 100), // Space for FAB
        ],
      ),
    );
  }


Widget _buildSchoolAdminDashboard() {
  return ListView(
    padding: const EdgeInsets.all(16.0),
    children: [
      _buildAnimatedSectionHeader('University Management', Icons.admin_panel_settings),
      const SizedBox(height: 16),
      ..._buildStaggeredAdminCards([
        {
          'icon': Icons.edit_document, 
          'title': 'Manage University Profile', 
          'subtitle': 'Update details, photos, and more.', 
          'color': Colors.blue,
          'onTap': () {
            print('Manage University Profile');
            Navigator.push(context, MaterialPageRoute(builder: (context) => UniversityManagementPage()));
          }
        },
        {
          'icon': Icons.people_alt_rounded, 
          'title': 'View Applications', 
          'subtitle': 'Review and manage student applications.', 
          'color': Colors.orange,
          'onTap': () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const AdmissionRequestsScreen()));
          }
        },
      ]),
    ],
  );
}

  Widget _buildSysAdminDashboard() {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        _buildAnimatedSectionHeader('System Administration', Icons.settings_applications),
        const SizedBox(height: 16),
        ..._buildStaggeredAdminCards([
          {'icon': Icons.supervised_user_circle_rounded, 'title': 'Manage Users', 'subtitle': 'View and manage all user accounts.', 'color': Colors.purple, 'onTap': () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => ManageUsersScreen()));
          }},
          {'icon': Icons.school_rounded, 'title': 'Manage Universities', 'subtitle': 'Add, edit, or remove university listings.', 'color': Colors.teal, 'onTap': () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => ManageUniversitiesScreen()));
          }},
          // {'icon': Icons.analytics_rounded, 'title': 'System Analytics', 'subtitle': 'View platform usage statistics.', 'color': Colors.indigo, 'onTap': () {print('System Analytics');}},
          // {'icon': Icons.storage_rounded, 'title': 'Data Management', 'subtitle': 'Seed or backup system data.', 'color': Colors.red, 'onTap': () {print('Data Management');}},
        ]),
      ],
    );
  }

  Widget _buildAnimatedSectionHeader(String title, IconData icon) {
    return AnimatedBuilder(
      animation: _staggerController,
      builder: (context, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(-1, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: _staggerController,
            curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
          )),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: _getGradientColorsForRole()),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEnhancedQuickActions() {
    return SizedBox(
      height: 140,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _quickActions.length,
        itemBuilder: (context, index) {
          return AnimatedBuilder(
            animation: _staggerController,
            builder: (context, child) {
              final intervalStart = index * 0.1;
              final intervalEnd = intervalStart + 0.5;
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: _staggerController,
                  curve: Interval(intervalStart, intervalEnd, curve: Curves.easeOut),
                )),
                child: _buildEnhancedQuickActionCard(_quickActions[index], index),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildEnhancedQuickActionCard(Map<String, dynamic> action, int index) {
    return AnimatedBuilder(
      animation: _floatingAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, math.sin((index * 0.5) + _floatingController.value * 2 * math.pi) * 2),
          child: GestureDetector(
            onTap: () => Navigator.pushNamed(context, action['route']),
            child: Container(
              width: 130,
              margin: const EdgeInsets.only(right: 16),
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: action['gradient'],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(action['icon'], color: Colors.white, size: 32),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          action['label'],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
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
      },
    );
  }

 

  List<Widget> _buildEnhancedDeadlineCards() {
    return _upcomingDeadlines.asMap().entries.map((entry) {
      final deadline = entry.value;
      final index = entry.key;
      
      return AnimatedBuilder(
        animation: _staggerController,
        builder: (context, child) {
          final intervalStart = index * 0.1 + 0.3;
          final intervalEnd = intervalStart + 0.4;
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: _staggerController,
              curve: Interval(intervalStart, intervalEnd, curve: Curves.easeOut),
            )),
            child: _buildEnhancedDeadlineCard(deadline, index),
          );
        },
      );
    }).toList();
  }

  Widget _buildEnhancedDeadlineCard(Map<String, dynamic> deadline, int index) {
    final priority = deadline['priority'] as String;
    final daysLeft = deadline['daysLeft'] as int;
    
    Color priorityColor = Colors.green;
    IconData priorityIcon = Icons.low_priority;
    
    switch (priority) {
      case 'high':
        priorityColor = Colors.red;
        priorityIcon = Icons.priority_high;
        break;
      case 'medium':
        priorityColor = Colors.orange;
        priorityIcon = Icons.remove;
        break;
      case 'low':
        priorityColor = Colors.green;
        priorityIcon = Icons.low_priority;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [Colors.white, priorityColor.withOpacity(0.02)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: priorityColor.withOpacity(0.2)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [priorityColor, priorityColor.withOpacity(0.7)]),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(priorityIcon, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        deadline['program'],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        deadline['university'],
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: priorityColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${priority.toUpperCase()} PRIORITY',
                          style: TextStyle(
                            color: priorityColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [priorityColor, priorityColor.withOpacity(0.8)]),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$daysLeft days',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'remaining',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

 

List<Widget> _buildStaggeredAdminCards(List<Map<String, dynamic>> cards) {
  return cards.asMap().entries.map((entry) {
    final card = entry.value;
    final index = entry.key;
    
    return AnimatedBuilder(
      animation: _staggerController,
      builder: (context, child) {
        final intervalStart = index * 0.1 + 0.2;
        final intervalEnd = intervalStart + 0.4;
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: _staggerController,
            curve: Interval(intervalStart, intervalEnd, curve: Curves.easeOut),
          )),
          child: GestureDetector(
            onTap: card['onTap'] as void Function()?,
            child: _buildEnhancedAdminActionCard(card, index),
          ),
        );
      },
    );
  }).toList();
}

  Widget _buildEnhancedAdminActionCard(Map<String, dynamic> card, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Material(
        elevation: 8,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: card['onTap'] as void Function()?,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: [Colors.white, card['color'].withOpacity(0.05)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(color: card['color'].withOpacity(0.2)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [card['color'], card['color'].withOpacity(0.7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      card['icon'],
                      size: 28,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          card['title'],
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          card['subtitle'],
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: card['color'].withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.arrow_forward_ios,
                      color: card['color'],
                      size: 16,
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

}

