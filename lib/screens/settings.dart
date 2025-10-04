import 'package:flutter/material.dart';
import 'package:nextstep/api/subjectmark/controller.dart';
import 'package:nextstep/api/subjectmark/model.dart';
import 'package:nextstep/screens/login.dart';
import 'package:nextstep/screens/ai_chat_screen.dart';
import 'package:nextstep/utils/shareprferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  static const routeName = '/settings';

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  final CustomSharePreference customSharePreference = CustomSharePreference();

  // Profile data
  String _studentName = "John Doe";
  String _studentEmail = "john.doe@email.com";
  String _studentPhone = "+1 234 567 8900";
  String _school = "Springfield High School";
  String _grade = "Grade 12";
  String _avatarUrl = "";

  // Settings
  bool _isDarkMode = false;
  bool _notificationsEnabled = true;
  bool _emailNotifications = true;
  bool _pushNotifications = true;
  bool _studyReminders = true;
  String _language = 'English';

  // Subjects and marks
  List<SubjectMark> _subjects = [];
  late final SubjectMarkController _subjectMarkController;

  final List<String> _languages = ['English', 'Spanish', 'French', 'German', 'Chinese'];

  @override
  void initState() {
    super.initState();
    _subjectMarkController = SubjectMarkController();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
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
    _loadSubjectMarks();
  }

  @override
  void dispose() {
    _animationController.dispose();
    // No need to dispose the controller as it doesn't have any resources to dispose
    super.dispose();
  }

  // Load subject marks from Firestore
  Future<void> _loadSubjectMarks() async {
    try {
      final marks = await _subjectMarkController.getSubjectMarks();
      if (mounted) {
        setState(() {
          _subjects = marks;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load subject marks: $e')),
        );
      }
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
                  _buildProfileSection(),
                  _buildQuickStatsCard(),
                  _buildSettingsSections(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 120.0,
      floating: false,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        title: const Text(
          'Settings',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            shadows: [Shadow(offset: Offset(1, 1), blurRadius: 3, color: Colors.black26)],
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
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => _showAvatarOptions(),
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Colors.blue.shade400, Colors.purple.shade400],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: _avatarUrl.isEmpty
                      ? const Icon(Icons.person, color: Colors.white, size: 40)
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(40),
                          child: Image.network(
                            _avatarUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.person, color: Colors.white, size: 40),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _studentName,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _grade,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _school,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _editProfile(),
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.edit, color: Colors.blue),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildProfileInfo(Icons.email, _studentEmail),
              const SizedBox(width: 16),
              _buildProfileInfo(Icons.phone, _studentPhone),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfileInfo(IconData icon, String info) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: Colors.grey[600]),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                info,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStatsCard() {
    double averageMark = _subjects.isEmpty ? 0 :
        _subjects.map((s) => s.mark).reduce((a, b) => a + b) / _subjects.length;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green.shade400, Colors.teal.shade400],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Career Profile Strength',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Strength: ${(averageMark * 5).toStringAsFixed(1)}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${_subjects.length} subjects tracked',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.trending_up,
              color: Colors.white,
              size: 32,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSections() {
    return Column(
      children: [
        _buildSettingsSection(
          'Guidance',
          [
            _buildSettingsTile(
              icon: Icons.school,
              title: 'Career Profile',
              subtitle: 'Manage your subjects and track grades',
              onTap: () => _showSubjectsDialog(),
              trailing: Text('${_subjects.length} subjects'),
            ),
            _buildSettingsTile(
              icon: Icons.assignment,
              title: 'Career Goals',
              subtitle: 'Set and track your academic targets',
              onTap: () => _showGoalsDialog(),
            ),
            _buildSettingsTile(
              icon: Icons.calendar_today,
              title: 'Action Plan',
              subtitle: 'Manage your study schedule',
              onTap: () => _showScheduleDialog(),
            ),
            _buildSettingsTile(
              icon: Icons.psychology_alt,
              title: 'AI Career Advisor',
              subtitle: 'Get personalized career advice based on your marks',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AIChatScreen()),
                );
              },
              textColor: Colors.blue,
            ),
          ],
        ),
        _buildSettingsSection(
          'Notifications',
          [
            _buildSwitchTile(
              icon: Icons.notifications,
              title: 'All Notifications',
              subtitle: 'Enable or disable notifications',
              value: _notificationsEnabled,
              onChanged: (value) {
                setState(() {
                  _notificationsEnabled = value;
                });
              },
            ),
            _buildSwitchTile(
              icon: Icons.email,
              title: 'Email Notifications',
              subtitle: 'Receive updates via email',
              value: _emailNotifications,
              onChanged: (value) {
                setState(() {
                  _emailNotifications = value;
                });
              },
            ),
            _buildSwitchTile(
              icon: Icons.phone_android,
              title: 'Push Notifications',
              subtitle: 'Receive push notifications',
              value: _pushNotifications,
              onChanged: (value) {
                setState(() {
                  _pushNotifications = value;
                });
              },
            ),
            _buildSwitchTile(
              icon: Icons.alarm,
              title: 'Study Reminders',
              subtitle: 'Get reminded about study sessions',
              value: _studyReminders,
              onChanged: (value) {
                setState(() {
                  _studyReminders = value;
                });
              },
            ),
          ],
        ),
        _buildSettingsSection(
          'Preferences',
          [
            _buildSwitchTile(
              icon: Icons.dark_mode,
              title: 'Dark Mode',
              subtitle: 'Switch to dark theme',
              value: _isDarkMode,
              onChanged: (value) {
                setState(() {
                  _isDarkMode = value;
                });
              },
            ),
            _buildSettingsTile(
              icon: Icons.language,
              title: 'Language',
              subtitle: 'Change app language',
              onTap: () => _showLanguageDialog(),
              trailing: Text(_language),
            ),
            _buildSettingsTile(
              icon: Icons.security,
              title: 'Privacy & Security',
              subtitle: 'Manage your privacy settings',
              onTap: () => _showPrivacyDialog(),
            ),
          ],
        ),
        _buildSettingsSection(
          'Support & About',
          [
            _buildSettingsTile(
              icon: Icons.help,
              title: 'Help & Support',
              subtitle: 'Get help and contact support',
              onTap: () => _showHelpDialog(),
            ),
            _buildSettingsTile(
              icon: Icons.feedback,
              title: 'Feedback',
              subtitle: 'Share your feedback with us',
              onTap: () => _showFeedbackDialog(),
            ),
            _buildSettingsTile(
              icon: Icons.info,
              title: 'About',
              subtitle: 'App version and information',
              onTap: () => _showAboutDialog(),
            ),
            _buildSettingsTile(
              icon: Icons.logout,
              title: 'Sign Out',
              subtitle: 'Sign out of your account',
              onTap: () => _signOut(),
              textColor: Colors.red,
            ),
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildSettingsSection(String title, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
          ...children,
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Widget? trailing,
    Color? textColor,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: (textColor ?? Colors.blue).withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: textColor ?? Colors.blue,
          size: 20,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
      subtitle: Text(subtitle),
      trailing: trailing ?? const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: Colors.blue,
          size: 20,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(subtitle),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: Colors.blue,
      ),
    );
  }

  // Dialog methods
  void _editProfile() {
    showDialog(
      context: context,
      builder: (context) => EditProfileDialog(
        name: _studentName,
        email: _studentEmail,
        phone: _studentPhone,
        school: _school,
        grade: _grade,
        onSave: (name, email, phone, school, grade) {
          setState(() {
            _studentName = name;
            _studentEmail = email;
            _studentPhone = phone;
            _school = school;
            _grade = grade;
          });
        },
      ),
    );
  }

  void _showSubjectsDialog() {
    showDialog(
      context: context,
      builder: (context) => const SubjectsDialog(),
    ).then((_) {
      // Refresh subjects when dialog is closed
      _loadSubjectMarks();
    });
  }

  void _showAvatarOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Change Profile Photo',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _avatarOption(Icons.camera_alt, 'Camera', () {}),
                _avatarOption(Icons.photo_library, 'Gallery', () {}),
                _avatarOption(Icons.delete, 'Remove', () {
                  setState(() {
                    _avatarUrl = '';
                  });
                  Navigator.pop(context);
                }),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _avatarOption(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.blue),
          ),
          const SizedBox(height: 8),
          Text(label),
        ],
      ),
    );
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: _languages.map((lang) => 
            RadioListTile<String>(
              title: Text(lang),
              value: lang,
              groupValue: _language,
              onChanged: (value) {
                setState(() {
                  _language = value!;
                });
                Navigator.pop(context);
              },
            ),
          ).toList(),
        ),
      ),
    );
  }

  void _showGoalsDialog() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Goals feature coming soon!')),
    );
  }

  void _showScheduleDialog() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Schedule feature coming soon!')),
    );
  }

  void _showPrivacyDialog() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Privacy settings coming soon!')),
    );
  }

  void _showHelpDialog() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Help center coming soon!')),
    );
  }

  void _showFeedbackDialog() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Feedback form coming soon!')),
    );
  }

  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: 'Student Hub',
      applicationVersion: '1.0.0',
      applicationIcon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade400, Colors.purple.shade400],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.school, color: Colors.white, size: 32),
      ),
    );
  }

  void _signOut() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context); // Close dialog first

              try {
                // Show loading indicator
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => const Center(
                    child: CircularProgressIndicator(),
                  ),
                );

                // Clear all user data and preferences
                await customSharePreference.clearAllPreferences();
                await customSharePreference.deletePreference('user');

                // Clear any additional cached data if needed
                // TODO: Add any additional cleanup here (e.g., clear local database, reset controllers)

                // Close loading dialog
                if (mounted) Navigator.pop(context);

                // Navigate to login screen
                if (mounted) {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    LoginScreen.routeName,
                    (route) => false, // Remove all previous routes
                  );
                }

                // Show success message (if context is still valid)
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Signed out successfully!')),
                  );
                }
              } catch (e) {
                // Close loading dialog if still open
                if (mounted && Navigator.canPop(context)) {
                  Navigator.pop(context);
                }

                // Show error message
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error signing out: $e')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}

// Custom Dialogs
class EditProfileDialog extends StatefulWidget {
  final String name, email, phone, school, grade;
  final Function(String, String, String, String, String) onSave;

  const EditProfileDialog({
    super.key,
    required this.name,
    required this.email,
    required this.phone,
    required this.school,
    required this.grade,
    required this.onSave,
  });

  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _schoolController;
  late TextEditingController _gradeController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.name);
    _emailController = TextEditingController(text: widget.email);
    _phoneController = TextEditingController(text: widget.phone);
    _schoolController = TextEditingController(text: widget.school);
    _gradeController = TextEditingController(text: widget.grade);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Profile'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone',
                prefixIcon: Icon(Icons.phone),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _schoolController,
              decoration: const InputDecoration(
                labelText: 'School',
                prefixIcon: Icon(Icons.school),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _gradeController,
              decoration: const InputDecoration(
                labelText: 'Grade',
                prefixIcon: Icon(Icons.grade),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            widget.onSave(
              _nameController.text,
              _emailController.text,
              _phoneController.text,
              _schoolController.text,
              _gradeController.text,
            );
            Navigator.pop(context);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class SubjectsDialog extends StatefulWidget {
  const SubjectsDialog({
    super.key,
  });

  @override
  State<SubjectsDialog> createState() => _SubjectsDialogState();
}

class _SubjectsDialogState extends State<SubjectsDialog> {
  List<SubjectMark> _subjects = [];
  late final SubjectMarkController _subjectMarkController;

  @override
  void initState() {
    super.initState();
    _subjectMarkController = SubjectMarkController();
    _loadSubjectMarks();
  }
  
  Future<void> _loadSubjectMarks() async {
    try {
      final marks = await _subjectMarkController.getSubjectMarks();
      if (mounted) {
        setState(() {
          _subjects = marks;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load subject marks: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: double.maxFinite,
        height: 600,
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                const Text(
                  'Subjects & Marks',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  onPressed: _addSubject,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: _subjects.length,
                itemBuilder: (context, index) {
                  final subject = _subjects[index];
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  subject.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () => _editSubject(index),
                                icon: const Icon(Icons.edit, size: 16),
                              ),
                              IconButton(
                                onPressed: () => _deleteSubject(index),
                                icon: const Icon(Icons.delete, size: 16, color: Colors.red),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Current: ${subject.mark}/20'),
                                    LinearProgressIndicator(
                                      value: subject.mark / 20,
                                      backgroundColor: Colors.grey[300],
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        subject.mark >= subject.mark
                                            ? Colors.green
                                            : Colors.orange,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Text('Target: ${subject.mark}/20'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text('Save'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _addSubject() {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    
    showDialog(
      context: context,
      builder: (context) => _SubjectEditDialog(
        onSave: (name, mark) async {
          final newMark = SubjectMark(
            name: name,
            mark: mark,
            uid: DateTime.now().millisecondsSinceEpoch.toString(),
          );
          
          try {
            await _subjectMarkController.addSubjectMark(newMark);
            // Close the dialog first
            if (mounted) {
              Navigator.of(context).pop();
              await _loadSubjectMarks();
              // Show success message using the saved scaffold messenger
              scaffoldMessenger.showSnackBar(
                const SnackBar(content: Text('Subject added successfully')),
              );
            }
          } catch (e) {
            // If there's an error, we don't close the dialog
            // This allows the user to try again
            if (mounted) {
              scaffoldMessenger.showSnackBar(
                SnackBar(content: Text('Failed to add subject: $e')),
              );
            }
          }
        },
      ),
    );
  }

  void _editSubject(int index) {
    final subject = _subjects[index];
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    
    showDialog(
      context: context,
      builder: (context) => _SubjectEditDialog(
        name: subject.name,
        currentMark: subject.mark,
        onSave: (name, mark) async {
          final updatedMark = SubjectMark(
            name: name,
            mark: mark,
            uid: subject.uid,
          );
          
          try {
            await _subjectMarkController.updateSubjectMark(subject, updatedMark);
            
            if (mounted) {
              Navigator.of(context).pop();
              await _loadSubjectMarks();
              scaffoldMessenger.showSnackBar(
                const SnackBar(content: Text('Subject updated successfully')),
              );
            }
          } catch (e) {
            if (mounted) {
              scaffoldMessenger.showSnackBar(
                SnackBar(content: Text('Failed to update subject: $e')),
              );
            }
          }
        },
      ),
    );
  }

  void _deleteSubject(int index) async {
    final subject = _subjects[index];
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    
    try {
      await _subjectMarkController.removeSubjectMark(subject);
      if (mounted) {
        await _loadSubjectMarks();
        scaffoldMessenger.showSnackBar(
          const SnackBar(content: Text('Subject deleted successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        scaffoldMessenger.showSnackBar(
          SnackBar(content: Text('Failed to delete subject: $e')),
        );
      }
    }
  }
}

class _SubjectEditDialog extends StatefulWidget {
  final String? name;
  final int? currentMark;
  final int? targetMark;
  final Function(String, int) onSave;

  const _SubjectEditDialog({
    this.name,
    this.currentMark,
    this.targetMark,
    required this.onSave,
  });

  @override
  State<_SubjectEditDialog> createState() => __SubjectEditDialogState();
}

class __SubjectEditDialogState extends State<_SubjectEditDialog> {
  late TextEditingController _nameController;
  late TextEditingController _currentController;
  late TextEditingController _targetController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.name ?? '');
    _currentController = TextEditingController(text: widget.currentMark?.toString() ?? '');
    _targetController = TextEditingController(text: widget.targetMark?.toString() ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _currentController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.name == null ? 'Add Subject' : 'Edit Subject'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Subject Name',
              prefixIcon: Icon(Icons.book),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _currentController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Current Mark (/20)',
              prefixIcon: Icon(Icons.grade),
            ),
          ),
          
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final name = _nameController.text.trim();
            final current = int.tryParse(_currentController.text) ?? 0;
            
            if (name.isNotEmpty && current >= 0 && current <= 20) {
              widget.onSave(name, current);
              Navigator.pop(context);
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Please enter valid subject information'),
                ),
              );
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

