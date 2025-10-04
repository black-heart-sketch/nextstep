import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nextstep/api/universities/model.dart';
import 'package:nextstep/api/user_db/user_class.dart' as user_db;
import 'package:nextstep/api/user_db/user_controller.dart';
import 'package:nextstep/ui/entry_point.dart';
import 'package:nextstep/api/admission/admission_controller.dart';
import 'package:nextstep/api/admission/model.dart';

class UniversityDetailScreen extends StatefulWidget {
  static const routeName = '/university-detail';
  final University university;

  const UniversityDetailScreen({super.key, required this.university});

  @override
  State<UniversityDetailScreen> createState() => _UniversityDetailScreenState();
}

class _UniversityDetailScreenState extends State<UniversityDetailScreen> 
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
    late String? _currentUserRole;
     late user_db.User? _currentUser;
   UserController? _userController;   


  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _userController = Provider.of<UserController>(context, listen: false);
    _currentUser = _userController?.currentUser;
    _currentUserRole = _userController?.currentUser?.role;
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          SliverToBoxAdapter(
            child: Column(
              children: [
                _buildUniversityHeader(),
                _buildStatsCards(),
                _buildTabSection(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _currentUserRole == 'student' 
          ? _buildApplyButton(context) 
          : null,
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 200,
      floating: false,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          widget.university.name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Theme.of(context).primaryColor,
                Theme.of(context).primaryColor.withOpacity(0.7),
              ],
            ),
          ),
          child: widget.university.imageUrl.isNotEmpty
              ? Stack(
                  children: [
                    Image.network(
                      widget.university.imageUrl,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      errorBuilder: (context, error, stackTrace) => _buildDefaultImage(),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.7),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
              : _buildDefaultImage(),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.share),
          onPressed: () => _shareUniversity(context),
        ),
        IconButton(
          icon: const Icon(Icons.bookmark_border),
          onPressed: () => _bookmarkUniversity(context),
        ),
      ],
    );
  }

  Widget _buildDefaultImage() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).primaryColor,
            Theme.of(context).primaryColor.withOpacity(0.8),
          ],
        ),
      ),
      child: const Center(
        child: Icon(
          Icons.school,
          size: 80,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildUniversityHeader() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.university.name,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.location_on, 
                                 size: 16, 
                                 color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Text(
                              '${widget.university.location}, ${widget.university.state}, ${widget.university.country}',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            widget.university.type,
                            style: TextStyle(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (widget.university.website.isNotEmpty)
                    IconButton(
                      onPressed: () => _launchWebsite(),
                      icon: const Icon(Icons.language),
                      style: IconButton.styleFrom(
                        backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                      ),
                    ),
                ],
              ),
              if (widget.university.description.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  widget.university.description,
                  style: TextStyle(
                    color: Colors.grey[700],
                    height: 1.5,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsCards() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              icon: Icons.star,
              title: 'Rating',
              value: '${widget.university.rating}/5.0',
              color: Colors.orange,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              icon: Icons.leaderboard,
              title: 'Ranking',
              value: '#${widget.university.ranking}',
              color: Colors.blue,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              icon: Icons.group,
              title: 'Students',
              value: _formatNumber(widget.university.studentCount),
              color: Colors.green,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              icon: Icons.percent,
              title: 'Acceptance',
              value: '${widget.university.acceptanceRate}%',
              color: Colors.purple,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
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
          TabBar(
            controller: _tabController,
            isScrollable: true,
            labelColor: Theme.of(context).primaryColor,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Theme.of(context).primaryColor,
            tabs: const [
              Tab(text: 'Overview'),
              Tab(text: 'Programs'),
              Tab(text: 'Requirements'),
              Tab(text: 'Scholarships'),
              Tab(text: 'Campus'),
              Tab(text: 'Deadlines'),
            ],
          ),
          SizedBox(
            height: 400,
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(),
                _buildProgramsTab(),
                _buildRequirementsTab(),
                _buildScholarshipsTab(),
                _buildCampusTab(),
                _buildDeadlinesTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildOverviewCard(
            'Financial Information',
            [
              _buildInfoRow(Icons.attach_money, 'Annual Tuition', 
                           '\$${_formatNumber(widget.university.tuition)}'),
            ],
          ),
          const SizedBox(height: 16),
          if (widget.university.notableAlumni.isNotEmpty)
            _buildOverviewCard(
              'Notable Alumni',
              widget.university.notableAlumni
                  .map((alumni) => _buildInfoRow(Icons.person, '', alumni))
                  .toList(),
            ),
          const SizedBox(height: 16),
          if (widget.university.stats.isNotEmpty)
            _buildOverviewCard(
              'Additional Statistics',
              widget.university.stats.entries
                  .map((entry) => _buildInfoRow(
                        Icons.analytics,
                        entry.key,
                        entry.value.toString(),
                      ))
                  .toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildProgramsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: widget.university.programs.isEmpty
          ? _buildEmptyState('No programs listed', Icons.school)
          : Column(
              children: widget.university.programs
                  .map((program) => _buildListItem(program, Icons.book))
                  .toList(),
            ),
    );
  }

  Widget _buildRequirementsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: widget.university.requirements.isEmpty
          ? _buildEmptyState('No requirements listed', Icons.checklist)
          : Column(
              children: widget.university.requirements
                  .map((req) => _buildListItem(req, Icons.check_circle))
                  .toList(),
            ),
    );
  }

  Widget _buildScholarshipsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: widget.university.scholarships.isEmpty
          ? _buildEmptyState('No scholarships listed', Icons.school)
          : Column(
              children: widget.university.scholarships
                  .map((scholarship) => _buildScholarshipCard(scholarship))
                  .toList(),
            ),
    );
  }

  Widget _buildCampusTab() {
    final campus = widget.university.campusInfo;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildOverviewCard(
            'Campus Information',
            [
              _buildInfoRow(Icons.straighten, 'Size', campus.size),
              _buildInfoRow(Icons.nature, 'Setting', campus.setting),
            ],
          ),
          const SizedBox(height: 16),
          if (widget.university.facilities.isNotEmpty)
            _buildOverviewCard(
              'Facilities',
              widget.university.facilities
                  .map((facility) => _buildInfoRow(Icons.apartment, '', facility))
                  .toList(),
            ),
          const SizedBox(height: 16),
          if (campus.clubs.isNotEmpty)
            _buildOverviewCard(
              'Clubs & Organizations',
              campus.clubs
                  .map((club) => _buildInfoRow(Icons.groups, '', club))
                  .toList(),
            ),
          const SizedBox(height: 16),
          if (campus.housing.isNotEmpty)
            _buildOverviewCard(
              'Housing Options',
              campus.housing.entries
                  .map((entry) => _buildInfoRow(
                        Icons.home,
                        entry.key,
                        '${entry.value} available',
                      ))
                  .toList(),
            ),
          const SizedBox(height: 16),
          if (campus.athletics.isNotEmpty)
            _buildOverviewCard(
              'Athletics',
              campus.athletics.entries
                  .map((entry) => _buildInfoRow(
                        Icons.sports,
                        entry.key,
                        entry.value,
                      ))
                  .toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildDeadlinesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: widget.university.deadlines.isEmpty
          ? _buildEmptyState('No deadlines listed', Icons.schedule)
          : Column(
              children: widget.university.deadlines
                  .map((deadline) => _buildDeadlineCard(deadline))
                  .toList(),
            ),
    );
  }

  Widget _buildOverviewCard(String title, List<Widget> children) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          if (title.isNotEmpty) ...[
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            const Text(': '),
          ],
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListItem(String text, IconData icon) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).primaryColor),
        title: Text(text),
        dense: true,
      ),
    );
  }

  Widget _buildScholarshipCard(Scholarship scholarship) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.school, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    scholarship.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _buildInfoRow(Icons.category, 'Type', scholarship.type),
            _buildInfoRow(Icons.attach_money, 'Amount', '\$${_formatNumber(scholarship.amount)}'),
            _buildInfoRow(Icons.person, 'Eligibility', scholarship.eligibility),
            _buildInfoRow(Icons.schedule, 'Deadline', scholarship.deadline),
          ],
        ),
      ),
    );
  }

  Widget _buildDeadlineCard(Deadline deadline) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: deadline.isPriority 
                    ? Colors.red.withOpacity(0.1)
                    : Theme.of(context).primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                deadline.isPriority ? Icons.priority_high : Icons.schedule,
                color: deadline.isPriority ? Colors.red : Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    deadline.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    deadline.type,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    deadline.date,
                    style: TextStyle(
                      color: deadline.isPriority ? Colors.red : Theme.of(context).primaryColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (deadline.isPriority)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'PRIORITY',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApplyButton(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _startApplicationFlow(context),
                icon: const Icon(Icons.send),
                label: const Text('Apply Now'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Theme.of(context).primaryColor),
              ),
              child: IconButton(
                onPressed: () => _contactUniversity(context),
                icon: Icon(
                  Icons.phone,
                  color: Theme.of(context).primaryColor,
                ),
                iconSize: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }

  void _launchWebsite() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opening ${widget.university.website}...')),
    );
  }

  void _shareUniversity(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sharing ${widget.university.name}...')),
    );
  }

  void _bookmarkUniversity(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${widget.university.name} bookmarked!')),
    );
  }

  void _contactUniversity(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Opening contact information...')),
    );
  }

  Future<void> _startApplicationFlow(BuildContext context) async {
    int step = 0;
    String? uploadedDoc;
    bool isSubmitting = false;
    String? submissionError;

    final admissionController = Provider.of<AdmissionRequestController>(context, listen: false);
    final userController = Provider.of<UserController>(context, listen: false);
    final currentUser = userController.currentUser;

    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to submit an application.')),
      );
      return;
    }

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Container(
                width: double.maxFinite,
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                          child: Icon(
                            Icons.school,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Apply to',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                widget.university.name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    LinearProgressIndicator(
                      value: (step + 1) / 3,
                      backgroundColor: Colors.grey[300],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Theme.of(context).primaryColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Step ${step + 1} of 3',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildApplicationStep(step, uploadedDoc, setState),
                    if (submissionError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 16.0),
                        child: Text(
                          'Error: $submissionError',
                          style: const TextStyle(color: Colors.red),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        if (step > 0)
                          Expanded(
                            child: OutlinedButton(
                              onPressed: isSubmitting
                                  ? null
                                  : () {
                                      setState(() {
                                        step--;
                                        submissionError = null;
                                      });
                                    },
                              child: const Text('Back'),
                            ),
                          ),
                        if (step > 0) const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: isSubmitting
                                ? null
                                : () async {
                                    if (step == 0) {
                                      setState(() => step = 1);
                                    } else if (step == 1) {
                                      if (uploadedDoc == null) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Please upload a document before proceeding.'),
                                          ),
                                        );
                                        return;
                                      }
                                      setState(() => step = 2);
                                    } else {
                                      // Final step: Submit application
                                      setState(() {
                                        isSubmitting = true;
                                        submissionError = null;
                                      });

                                      final newRequest = AdmissionRequest(
                                        id: '', // Firestore will generate this
                                        studentId: currentUser.userId!,
                                        studentName: currentUser.name ?? 'Unknown Student',
                                        studentEmail: currentUser.email ?? 'unknown@example.com',
                                        schoolId: widget.university.id,
                                        schoolName: widget.university.name,
                                        status: 'pending',
                                        submissionDate: DateTime.now().toIso8601String(),
                                        reviewDate: '', // Will be set on review
                                        academicInfo: {'document': uploadedDoc}, // Placeholder for academic info
                                        applicationType: 'regular',
                                      );

                                      final success = await admissionController.createAdmissionRequest(newRequest);

                                      if (success) {
                                        Navigator.of(ctx).pop();
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text('Application submitted to ${widget.university.name}'),
                                            action: SnackBarAction(
                                              label: 'View',
                                              onPressed: () {
                                                // TODO: Navigate to application status screen
                                              },
                                            ),
                                          ),
                                        );
                                      } else {
                                        setState(() {
                                          submissionError = admissionController.errorMessage ?? 'Failed to submit application.';
                                        });
                                      }
                                      setState(() => isSubmitting = false);
                                    }
                                  },
                            child: isSubmitting
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(step == 2 ? 'Submit Application' : 'Continue'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: isSubmitting ? null : () => Navigator.of(ctx).pop(),
                      child: const Text('Cancel'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildApplicationStep(int step, String? uploadedDoc, StateSetter setState) {
    switch (step) {
      case 0:
        return Column(
          children: [
            Icon(
              Icons.info_outline,
              size: 48,
              color: Theme.of(context).primaryColor,
            ),
            const SizedBox(height: 16),
            const Text(
              'Application Confirmation',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Are you ready to start your application? Your information will be sent to the university for review.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        );
      case 1:
        return Column(
          children: [
            Icon(
              Icons.upload_file,
              size: 48,
              color: Theme.of(context).primaryColor,
            ),
            const SizedBox(height: 16),
            const Text(
              'Document Upload',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Please upload your required documents to complete your application.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Icon(
                    uploadedDoc != null ? Icons.check_circle : Icons.cloud_upload,
                    size: 32,
                    color: uploadedDoc != null ? Colors.green : Colors.grey,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    uploadedDoc ?? 'No document uploaded',
                    style: TextStyle(
                      color: uploadedDoc != null ? Colors.green : Colors.grey,
                      fontWeight: uploadedDoc != null ? FontWeight.w500 : null,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        uploadedDoc = 'transcript.pdf';
                      });
                    },
                    icon: const Icon(Icons.attach_file),
                    label: Text(uploadedDoc == null ? 'Choose File' : 'Change File'),
                  ),
                ],
              ),
            ),
          ],
        );
      case 2:
        return Column(
          children: [
            Icon(
              Icons.check_circle,
              size: 48,
              color: Colors.green,
            ),
            const SizedBox(height: 16),
            const Text(
              'Ready to Submit!',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your application is complete and ready to be submitted to the university.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        );
      default:
        return Container();
    }
  }
}