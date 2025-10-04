import 'package:flutter/material.dart';
import 'package:animations/animations.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';
import 'package:nextstep/screens/home.dart';
import 'package:nextstep/screens/universities.dart';
import 'package:nextstep/screens/explore.dart';
import 'package:nextstep/screens/settings.dart';
import 'package:nextstep/screens/admin_settings.dart';
import 'package:nextstep/screens/login.dart';
import 'package:nextstep/api/user_db/user_controller.dart';

enum UserRole { visitor, student, schoolAdmin, sysAdmin }

class EntryPoint extends StatefulWidget {
  const EntryPoint({super.key});

  static const routeName = '/entry_point';

  @override
  State<EntryPoint> createState() => _EntryPointState();
}

class _EntryPointState extends State<EntryPoint> with TickerProviderStateMixin {
  int currentIndex = 0;
  UserRole _currentUserRole = UserRole.visitor;
  bool _isLoading = true;
  final Logger _logger = Logger();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUser();
    });
  }

  Future<void> _loadUser() async {
    if (!mounted) return;
    
    setState(() => _isLoading = true);
    
    try {
      final userController = Provider.of<UserController>(context, listen: false);
      
      // Ensure user is loaded
      await userController.initializeCurrentUser();
      
      if (!mounted) return;
      
      // Update role based on user data
      _currentUserRole = _getUserRole(userController);
      
      _logger.i('User role updated to: $_currentUserRole');
      _logger.i('Current user: ${userController.currentUser?.name}');
      _logger.i('User role from data: ${userController.currentUser?.role}');
      
      // Reset index when role changes
      setState(() {
        currentIndex = 0;
      });
    } catch (e) {
      _logger.e('Error loading user: $e');
      // Default to visitor on error
      if (mounted) {
        setState(() {
          _currentUserRole = UserRole.visitor;
          currentIndex = 0;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  UserRole _getUserRole(UserController userController) {
    if (userController.currentUser == null) {
      return UserRole.visitor;
    }

    final role = userController.currentUser!.role?.toLowerCase();
    _logger.d('Processing user role: $role');

    switch (role) {
      case 'admin':
      case 'sysadmin':
      case 'system_admin':
        return UserRole.sysAdmin;
      case 'school_admin':
      case 'schooladmin':
        return UserRole.schoolAdmin;
      case 'student':
      case 'user':
        return UserRole.student;
      default:
        return UserRole.visitor;
    }
  }

  List<Widget> get _pagesForRole {
    switch (_currentUserRole) {
      case UserRole.student:
        return const [
          HomeScreen(),
          UniversitiesScreen(),
          ExploreScreen(),
          SettingsScreen(),
        ];
      case UserRole.schoolAdmin:
      case UserRole.sysAdmin:
        return const [
          HomeScreen(),
          UniversitiesScreen(),
          AdminSettingsScreen(),
        ];
      case UserRole.visitor:
        return const [
          HomeScreen(),
          UniversitiesScreen(),
          LoginScreen(),
        ];
    }
  }

  List<String> get _titlesForRole {
    switch (_currentUserRole) {
      case UserRole.student:
        return const ['Home', 'Find Universities', 'Explore', 'Profile'];
      case UserRole.schoolAdmin:
      case UserRole.sysAdmin:
        return const ['Dashboard', 'Universities', 'Settings'];
      case UserRole.visitor:
        return const ['Home', 'Universities', 'Login'];
    }
  }

  List<BottomNavigationBarItem> get _navItemsForRole {
    switch (_currentUserRole) {
      case UserRole.student:
        return const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.school_outlined),
            activeIcon: Icon(Icons.school),
            label: 'Universities',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            activeIcon: Icon(Icons.explore),
            label: 'Explore',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ];
      case UserRole.schoolAdmin:
      case UserRole.sysAdmin:
        return const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.school_outlined),
            activeIcon: Icon(Icons.school),
            label: 'Universities',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            activeIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ];
      case UserRole.visitor:
        return const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.school_outlined),
            activeIcon: Icon(Icons.school),
            label: 'Universities',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.login_outlined),
            activeIcon: Icon(Icons.login),
            label: 'Login',
          ),
        ];
    }
  }

  List<Color> get _gradientColors {
    switch (_currentUserRole) {
      case UserRole.student:
        return [Colors.blue, Colors.purple];
      case UserRole.schoolAdmin:
        return [Colors.green, Colors.teal];
      case UserRole.sysAdmin:
        return [Colors.red, Colors.orange];
      case UserRole.visitor:
        return [Colors.grey, Colors.blueGrey];
    }
  }

  void _onTabTapped(int index) {
    _logger.d('Tab tapped: $index, current role: $_currentUserRole');
    
    // Validate index against available pages
    if (index >= 0 && index < _pagesForRole.length) {
      setState(() {
        currentIndex = index;
      });
    } else {
      _logger.w('Invalid tab index: $index for role: $_currentUserRole');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UserController>(
      builder: (context, userController, child) {
        // Update role when user changes
        final newRole = _getUserRole(userController);
        if (newRole != _currentUserRole && !_isLoading) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _currentUserRole = newRole;
                currentIndex = 0; // Reset to first tab when role changes
              });
            }
          });
        }

        if (_isLoading) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading...'),
                ],
              ),
            ),
          );
        }

        // Ensure currentIndex is valid for current role
        if (currentIndex >= _pagesForRole.length) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                currentIndex = 0;
              });
            }
          });
          return const SizedBox(); // Return empty while adjusting index
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(_titlesForRole[currentIndex]),
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            leading: const SizedBox(),
            leadingWidth: 0,
            actions: [
              if (_currentUserRole != UserRole.visitor) ...[
                IconButton(
                  onPressed: () {
                    // Search functionality
                  },
                  icon: const Icon(Icons.search),
                ),
                IconButton(
                  onPressed: () {
                    // Notifications
                  },
                  icon: const Icon(Icons.notifications_outlined),
                ),
              ],
              if (userController.currentUser != null)
                Padding(
                  padding: const EdgeInsets.only(right: 16.0, left: 8.0),
                  child: GestureDetector(
                    onTap: () {
                      // Navigate to profile or show menu
                    },
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: _gradientColors[0],
                      // backgroundImage: userController.currentUser?.photoUrl != null
                      //     ? NetworkImage(userController.currentUser!.photoUrl!)
                      //     : null,
                      child: //userController.currentUser?.photoUrl == null ? 
                          Text(
                              userController.currentUser?.name?.isNotEmpty == true
                                  ? userController.currentUser!.name![0].toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          //: null,
                    ),
                  ),
                ),
            ],
          ),
          body: PageTransitionSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation, secondaryAnimation) {
              return FadeThroughTransition(
                animation: animation,
                secondaryAnimation: secondaryAnimation,
                child: child,
              );
            },
            child: KeyedSubtree(
              key: ValueKey('${_currentUserRole}_$currentIndex'),
              child: _pagesForRole[currentIndex],
            ),
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.light
                  ? Colors.white
                  : const Color(0xFF101015),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: BottomNavigationBar(
                currentIndex: currentIndex,
                onTap: _onTabTapped,
                type: BottomNavigationBarType.fixed,
                items: _navItemsForRole,
                selectedItemColor: _gradientColors[0],
                unselectedItemColor: Colors.grey[600],
                selectedFontSize: 12,
                unselectedFontSize: 10,
                elevation: 0, // Remove elevation since we're using container shadow
                backgroundColor: Colors.transparent,
                selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        );
      },
    );
  }
}