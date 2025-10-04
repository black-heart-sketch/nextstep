import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nextstep/api/universities/controller.dart';
import 'package:nextstep/api/universities/model.dart';

class UniversityManagementPage extends StatefulWidget {
  const UniversityManagementPage({Key? key}) : super(key: key);
  static const routeName = '/manage-university';

  @override
  State<UniversityManagementPage> createState() => _UniversityManagementPageState();
}

class _UniversityManagementPageState extends State<UniversityManagementPage> 
    with TickerProviderStateMixin {
  final UniversityController _controller = UniversityController();
  University? _linkedUniversity;
  bool _isLoading = true;
  bool _isSubmitting = false;

  // Step management
  int _currentStep = 0;
  late PageController _pageController;
  late AnimationController _animationController;
  late Animation<double> _slideAnimation;

  final int _totalSteps = 6;
  final List<String> _stepTitles = [
    'Basic Info',
    'Academic Details',
    'Requirements',
    'Programs & Facilities',
    'Campus Life',
    'Review & Submit'
  ];

  // Form controllers
  final _formKeys = List.generate(6, (index) => GlobalKey<FormState>());
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _countryController = TextEditingController();
  final _stateController = TextEditingController();
  final _tuitionController = TextEditingController();
  final _ratingController = TextEditingController();
  final _rankingController = TextEditingController();
  final _studentCountController = TextEditingController();
  final _acceptanceRateController = TextEditingController();
  final _websiteController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imageUrlController = TextEditingController();

  String _selectedType = 'Public';
  final List<String> _universityTypes = ['Public', 'Private', 'Community'];
  
  List<String> _requirements = [];
  List<String> _programs = [];
  List<String> _facilities = [];
  List<String> _notableAlumni = [];
  List<String> _clubs = [];
  List<Scholarship> _scholarships = [];
  List<Deadline> _deadlines = [];

  // Campus info
  final _campusSizeController = TextEditingController();
  String _campusSetting = 'Urban';
  final List<String> _campusSettings = ['Urban', 'Suburban', 'Rural'];
  Map<String, int> _housing = {};
  Map<String, String> _athletics = {};

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slideAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _loadUserUniversity();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animationController.dispose();
    _nameController.dispose();
    _locationController.dispose();
    _countryController.dispose();
    _stateController.dispose();
    _tuitionController.dispose();
    _ratingController.dispose();
    _rankingController.dispose();
    _studentCountController.dispose();
    _acceptanceRateController.dispose();
    _websiteController.dispose();
    _descriptionController.dispose();
    _imageUrlController.dispose();
    _campusSizeController.dispose();
    super.dispose();
  }

  Future<void> _loadUserUniversity() async {
    try {
      setState(() => _isLoading = true);
      final university = await _controller.getUserLinkedUniversity();
      setState(() {
        _linkedUniversity = university;
        if (university != null) {
          _populateFormWithUniversity(university);
        }
      });
    } catch (e) {
      _showErrorSnackBar('Failed to load university: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _populateFormWithUniversity(University university) {
    _nameController.text = university.name;
    _locationController.text = university.location;
    _countryController.text = university.country;
    _stateController.text = university.state;
    _tuitionController.text = university.tuition.toString();
    _ratingController.text = university.rating.toString();
    _rankingController.text = university.ranking.toString();
    _studentCountController.text = university.studentCount.toString();
    _acceptanceRateController.text = university.acceptanceRate.toString();
    _websiteController.text = university.website;
    _descriptionController.text = university.description;
    _imageUrlController.text = university.imageUrl;
    _selectedType = university.type;
    
    _requirements = List.from(university.requirements);
    _programs = List.from(university.programs);
    _facilities = List.from(university.facilities);
    _notableAlumni = List.from(university.notableAlumni);
    _scholarships = List.from(university.scholarships);
    _deadlines = List.from(university.deadlines);
    
    _campusSizeController.text = university.campusInfo.size;
    _campusSetting = university.campusInfo.setting;
    _housing = Map.from(university.campusInfo.housing);
    _clubs = List.from(university.campusInfo.clubs);
    _athletics = Map.from(university.campusInfo.athletics);
  }

  void _nextStep() {
    if (_currentStep < _totalSteps - 1) {
      // Validate current step before proceeding
      if (_validateCurrentStep()) {
        setState(() => _currentStep++);
        _pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
        _animationController.forward(from: 0);
      }
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      _animationController.forward(from: 0);
    }
  }

  bool _validateCurrentStep() {
    final formKey = _formKeys[_currentStep];
    return formKey.currentState?.validate() ?? true;
  }

  void _goToStep(int step) {
    if (step >= 0 && step < _totalSteps) {
      setState(() => _currentStep = step);
      _pageController.animateToPage(
        step,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      _animationController.forward(from: 0);
    }
  }

  Future<void> _submitUniversity() async {
    // Validate all forms
    bool allValid = true;
    for (final formKey in _formKeys) {
      if (!(formKey.currentState?.validate() ?? true)) {
        allValid = false;
        break;
      }
    }

    if (!allValid) {
      _showErrorSnackBar('Please complete all required fields');
      return;
    }

    try {
      setState(() => _isSubmitting = true);

      final university = University(
        id: _linkedUniversity?.id ?? '',
        uid: _linkedUniversity?.uid ?? DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        location: _locationController.text.trim(),
        country: _countryController.text.trim(),
        state: _stateController.text.trim(),
        tuition: int.tryParse(_tuitionController.text) ?? 0,
        rating: double.tryParse(_ratingController.text) ?? 0.0,
        ranking: int.tryParse(_rankingController.text) ?? 0,
        studentCount: int.tryParse(_studentCountController.text) ?? 0,
        acceptanceRate: double.tryParse(_acceptanceRateController.text) ?? 0.0,
        website: _websiteController.text.trim(),
        description: _descriptionController.text.trim(),
        imageUrl: _imageUrlController.text.trim(),
        type: _selectedType,
        requirements: _requirements,
        programs: _programs,
        facilities: _facilities,
        notableAlumni: _notableAlumni,
        scholarships: _scholarships,
        deadlines: _deadlines,
        stats: {},
        campusInfo: CampusInfo(
          size: _campusSizeController.text.trim(),
          setting: _campusSetting,
          housing: _housing,
          clubs: _clubs,
          athletics: _athletics,
        ),
      );

      await _controller.createOrUpdateUniversity(university);
      
      _showSuccessSnackBar(_linkedUniversity == null 
          ? 'University created successfully!' 
          : 'University updated successfully!');
      
      await _loadUserUniversity();
      Navigator.pop(context);
    } catch (e) {
      _showErrorSnackBar('Failed to save university: $e');
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_linkedUniversity == null ? 'Create University' : 'Update University'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          if (_linkedUniversity != null)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => _showDeleteConfirmation(),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_linkedUniversity == null) {
      return _buildCreateView();
    } else {
      return _buildUpdateView();
    }
  }

  Widget _buildCreateView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.school,
                      size: 64,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No University Linked',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Create your university profile to get started with our step-by-step process',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _showStepperForm(),
                      icon: const Icon(Icons.add),
                      label: const Text('Create University'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                        textStyle: const TextStyle(fontSize: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpdateView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.school,
                          color: Theme.of(context).primaryColor,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _linkedUniversity!.name,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_linkedUniversity!.location}, ${_linkedUniversity!.country}',
                              style: const TextStyle(color: Colors.grey, fontSize: 14),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Theme.of(context).primaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                _linkedUniversity!.type,
                                style: TextStyle(
                                  color: Theme.of(context).primaryColor,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard('Rating', '${_linkedUniversity!.rating}/5.0', Icons.star),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard('Ranking', '#${_linkedUniversity!.ranking}', Icons.emoji_events),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard('Students', _formatNumber(_linkedUniversity!.studentCount), Icons.people),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _showStepperForm(),
                      icon: const Icon(Icons.edit),
                      label: const Text('Update University'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                        textStyle: const TextStyle(fontSize: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).primaryColor.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: Theme.of(context).primaryColor,
            size: 20,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }

  void _showStepperForm() {
    setState(() {
      _currentStep = 0;
    });
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          height: MediaQuery.of(context).size.height * 0.95,
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.05),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _linkedUniversity == null ? 'Create University' : 'Update University',
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              'Step ${_currentStep + 1} of $_totalSteps: ${_stepTitles[_currentStep]}',
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildProgressIndicator(),
                  ],
                ),
              ),
              // Form Content
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setModalState(() => _currentStep = index);
                  },
                  children: [
                    _buildStep1(), // Basic Info
                    _buildStep2(), // Academic Details
                    _buildStep3(), // Requirements
                    _buildStep4(), // Programs & Facilities
                    _buildStep5(), // Campus Life
                    _buildStep6(), // Review
                  ],
                ),
              ),
              // Navigation
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  border: Border(top: BorderSide(color: Colors.grey.shade200)),
                ),
                child: Row(
                  children: [
                    if (_currentStep > 0)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            _previousStep();
                            setModalState(() {});
                          },
                          icon: const Icon(Icons.arrow_back),
                          label: const Text('Previous'),
                        ),
                      ),
                    if (_currentStep > 0) const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isSubmitting ? null : () {
                          if (_currentStep < _totalSteps - 1) {
                            _nextStep();
                            setModalState(() {});
                          } else {
                            _submitUniversity();
                          }
                        },
                        icon: _isSubmitting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Icon(_currentStep < _totalSteps - 1 ? Icons.arrow_forward : Icons.check),
                        label: Text(_currentStep < _totalSteps - 1 ? 'Next' : 'Submit'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Row(
      children: List.generate(_totalSteps, (index) {
        final isCompleted = index < _currentStep;
        final isCurrent = index == _currentStep;
        
        return Expanded(
          child: GestureDetector(
            onTap: () => _goToStep(index),
            child: Container(
              margin: EdgeInsets.only(right: index < _totalSteps - 1 ? 8 : 0),
              child: Column(
                children: [
                  Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: isCompleted || isCurrent
                          ? Theme.of(context).primaryColor
                          : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _stepTitles[index],
                    style: TextStyle(
                      fontSize: 10,
                      color: isCompleted || isCurrent
                          ? Theme.of(context).primaryColor
                          : Colors.grey,
                      fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildStep1() {
    return SlideTransition(
      position: _slideAnimation.drive(
        Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero),
      ),
      child: Form(
        key: _formKeys[0],
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Basic Information',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Let\'s start with the basic details of your university',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'University Name *',
                  prefixIcon: Icon(Icons.school),
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value?.isEmpty == true ? 'Name is required' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _locationController,
                      decoration: const InputDecoration(
                        labelText: 'City/Location *',
                        prefixIcon: Icon(Icons.location_city),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) => value?.isEmpty == true ? 'Location is required' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _stateController,
                      decoration: const InputDecoration(
                        labelText: 'State/Province',
                        prefixIcon: Icon(Icons.location_on),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _countryController,
                      decoration: const InputDecoration(
                        labelText: 'Country *',
                        prefixIcon: Icon(Icons.public),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) => value?.isEmpty == true ? 'Country is required' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedType,
                      decoration: const InputDecoration(
                        labelText: 'University Type *',
                        prefixIcon: Icon(Icons.business),
                        border: OutlineInputBorder(),
                      ),
                      items: _universityTypes.map((type) => DropdownMenuItem(
                        value: type,
                        child: Text(type),
                      )).toList(),
                      onChanged: (value) => setState(() => _selectedType = value!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _websiteController,
                decoration: const InputDecoration(
                  labelText: 'Official Website',
                  prefixIcon: Icon(Icons.web),
                  border: OutlineInputBorder(),
                  hintText: 'https://www.university.edu',
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'University Description',
                  prefixIcon: Icon(Icons.description),
                  border: OutlineInputBorder(),
                  hintText: 'Brief description of the university...',
                ),
                maxLines: 4,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep2() {
    return SlideTransition(
      position: _slideAnimation.drive(
        Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero),
      ),
      child: Form(
        key: _formKeys[1],
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Academic Information',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tell us about the academic aspects of your university',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _tuitionController,
                      decoration: const InputDecoration(
                        labelText: 'Annual Tuition (\$)',
                        prefixIcon: Icon(Icons.attach_money),
                        border: OutlineInputBorder(),
                        hintText: '50000',
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _studentCountController,
                      decoration: const InputDecoration(
                        labelText: 'Total Students',
                        prefixIcon: Icon(Icons.people),
                        border: OutlineInputBorder(),
                        hintText: '15000',
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _ratingController,
                      decoration: const InputDecoration(
                        labelText: 'Rating (0-5)',
                        prefixIcon: Icon(Icons.star),
                        border: OutlineInputBorder(),
                        hintText: '4.2',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _rankingController,
                      decoration: const InputDecoration(
                        labelText: 'National Ranking',
                        prefixIcon: Icon(Icons.emoji_events),
                        border: OutlineInputBorder(),
                        hintText: '25',
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _acceptanceRateController,
                decoration: const InputDecoration(
                  labelText: 'Acceptance Rate (%)',
                  prefixIcon: Icon(Icons.how_to_reg),
                  border: OutlineInputBorder(),
                  hintText: '65.5',
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep3() {
    return SlideTransition(
      position: _slideAnimation.drive(
        Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero),
      ),
      child: Form(
        key: _formKeys[2],
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Admission Requirements',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'What are the requirements for admission to your university?',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              _buildInteractiveListSection(
                'Admission Requirements',
                _requirements,
                'High School Diploma',
                Icons.assignment_turned_in,
                'Add requirements like GPA, test scores, essays, etc.',
              ),
              const SizedBox(height: 24),
              _buildScholarshipsSection(),
              const SizedBox(height: 24),
              _buildDeadlinesSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep4() {
    return SlideTransition(
      position: _slideAnimation.drive(
        Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero),
      ),
      child: Form(
        key: _formKeys[3],
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Programs & Facilities',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tell us about the academic programs and facilities available',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              _buildInteractiveListSection(
                'Academic Programs',
                _programs,
                'Computer Science',
                Icons.computer,
                'Add degree programs offered by your university',
              ),
              const SizedBox(height: 24),
              _buildInteractiveListSection(
                'Campus Facilities',
                _facilities,
                'Library',
                Icons.local_library,
                'Add facilities like libraries, labs, sports centers, etc.',
              ),
              const SizedBox(height: 24),
              _buildInteractiveListSection(
                'Notable Alumni',
                _notableAlumni,
                'John Doe - CEO of TechCorp',
                Icons.star_border,
                'Add famous graduates or notable achievements',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep5() {
    return SlideTransition(
      position: _slideAnimation.drive(
        Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero),
      ),
      child: Form(
        key: _formKeys[4],
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Campus Life',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Describe the campus environment and student life',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _campusSizeController,
                      decoration: const InputDecoration(
                        labelText: 'Campus Size',
                        prefixIcon: Icon(Icons.landscape),
                        border: OutlineInputBorder(),
                        hintText: '500 acres',
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _campusSetting,
                      decoration: const InputDecoration(
                        labelText: 'Campus Setting',
                        prefixIcon: Icon(Icons.nature),
                        border: OutlineInputBorder(),
                      ),
                      items: _campusSettings.map((setting) => DropdownMenuItem(
                        value: setting,
                        child: Text(setting),
                      )).toList(),
                      onChanged: (value) => setState(() => _campusSetting = value!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildInteractiveListSection(
                'Clubs & Organizations',
                _clubs,
                'Student Government',
                Icons.groups,
                'Add student clubs, societies, and organizations',
              ),
              const SizedBox(height: 24),
              _buildHousingSection(),
              const SizedBox(height: 24),
              _buildAthleticsSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep6() {
    return SlideTransition(
      position: _slideAnimation.drive(
        Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero),
      ),
      child: Form(
        key: _formKeys[5],
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Review & Submit',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Review all the information before submitting',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              _buildReviewCard('Basic Information', [
                'Name: ${_nameController.text}',
                'Location: ${_locationController.text}, ${_stateController.text}',
                'Country: ${_countryController.text}',
                'Type: $_selectedType',
                'Website: ${_websiteController.text}',
              ], Icons.info),
              const SizedBox(height: 16),
              _buildReviewCard('Academic Details', [
                'Tuition: \${_tuitionController.text}',
                'Students: ${_studentCountController.text}',
                'Rating: ${_ratingController.text}/5.0',
                'Ranking: #${_rankingController.text}',
                'Acceptance Rate: ${_acceptanceRateController.text}%',
              ], Icons.school),
              const SizedBox(height: 16),
              _buildReviewCard('Programs & Requirements', [
                'Programs: ${_programs.length} listed',
                'Requirements: ${_requirements.length} listed',
                'Facilities: ${_facilities.length} listed',
                'Scholarships: ${_scholarships.length} available',
                'Deadlines: ${_deadlines.length} set',
              ], Icons.list_alt),
              const SizedBox(height: 16),
              _buildReviewCard('Campus Life', [
                'Campus Size: ${_campusSizeController.text}',
                'Setting: $_campusSetting',
                'Clubs: ${_clubs.length} organizations',
                'Housing Options: ${_housing.length} types',
                'Athletics: ${_athletics.length} sports',
              ], Icons.school),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Theme.of(context).primaryColor.withOpacity(0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      color: Theme.of(context).primaryColor,
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Ready to submit! All information will be saved to your university profile.',
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInteractiveListSection(
    String title,
    List<String> items,
    String hintText,
    IconData icon,
    String description,
  ) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => _showAddItemDialog(title, items, hintText),
                  icon: Icon(Icons.add, color: Theme.of(context).primaryColor),
                  style: IconButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 16),
            if (items.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.add_circle_outline,
                      size: 48,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No ${title.toLowerCase()} added yet',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tap + to add your first item',
                      style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                    ),
                  ],
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: items.map((item) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  child: Chip(
                    avatar: Icon(icon, size: 16),
                    label: Text(item),
                    onDeleted: () => setState(() => items.remove(item)),
                    deleteIcon: const Icon(Icons.close, size: 16),
                    backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                  ),
                )).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildScholarshipsSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.school, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Scholarships',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => _showAddScholarshipDialog(),
                  icon: Icon(Icons.add, color: Theme.of(context).primaryColor),
                  style: IconButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Add available scholarships and financial aid options',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 16),
            if (_scholarships.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.attach_money,
                      size: 48,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No scholarships added yet',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ],
                ),
              )
            else
              Column(
                children: _scholarships.map((scholarship) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.attach_money),
                    title: Text(scholarship.name),
                    subtitle: Text('\${scholarship.amount} - ${scholarship.type}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => setState(() => _scholarships.remove(scholarship)),
                    ),
                  ),
                )).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeadlinesSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.schedule, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Application Deadlines',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => _showAddDeadlineDialog(),
                  icon: Icon(Icons.add, color: Theme.of(context).primaryColor),
                  style: IconButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Set important application deadlines and dates',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 16),
            if (_deadlines.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.event,
                      size: 48,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No deadlines set yet',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ],
                ),
              )
            else
              Column(
                children: _deadlines.map((deadline) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Icon(
                      deadline.isPriority ? Icons.priority_high : Icons.schedule,
                      color: deadline.isPriority ? Colors.red : null,
                    ),
                    title: Text(deadline.name),
                    subtitle: Text('${deadline.date} - ${deadline.type}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => setState(() => _deadlines.remove(deadline)),
                    ),
                  ),
                )).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHousingSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.home, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Housing Options',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => _showAddHousingDialog(),
                  icon: Icon(Icons.add, color: Theme.of(context).primaryColor),
                  style: IconButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_housing.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.home_outlined,
                      size: 48,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No housing options added yet',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ],
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _housing.entries.map((entry) => Chip(
                  avatar: const Icon(Icons.home, size: 16),
                  label: Text('${entry.key}: ${entry.value}'),
                  onDeleted: () => setState(() => _housing.remove(entry.key)),
                )).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAthleticsSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.sports, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Athletics & Sports',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => _showAddAthleticsDialog(),
                  icon: Icon(Icons.add, color: Theme.of(context).primaryColor),
                  style: IconButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_athletics.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.sports_outlined,
                      size: 48,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No sports/athletics added yet',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ],
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _athletics.entries.map((entry) => Chip(
                  avatar: const Icon(Icons.sports, size: 16),
                  label: Text('${entry.key}: ${entry.value}'),
                  onDeleted: () => setState(() => _athletics.remove(entry.key)),
                )).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewCard(String title, List<String> items, IconData icon) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Icon(Icons.check, size: 16, color: Colors.green),
                  const SizedBox(width: 8),
                  Expanded(child: Text(item)),
                ],
              ),
            )).toList(),
          ],
        ),
      ),
    );
  }

  void _showAddItemDialog(String title, List<String> items, String hintText) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add ${title.substring(0, title.length - 1)}'),
        content: TextFormField(
          controller: controller,
          decoration: InputDecoration(
            labelText: title.substring(0, title.length - 1),
            hintText: hintText,
            border: const OutlineInputBorder(),
          ),
          autofocus: true,
          onFieldSubmitted: (value) {
            if (value.trim().isNotEmpty) {
              setState(() => items.add(value.trim()));
              Navigator.pop(context);
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                setState(() => items.add(controller.text.trim()));
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showAddScholarshipDialog() {
    final nameController = TextEditingController();
    final amountController = TextEditingController();
    final eligibilityController = TextEditingController();
    final deadlineController = TextEditingController();
    String selectedType = 'Merit-based';
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Scholarship'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Scholarship Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: amountController,
                        decoration: const InputDecoration(
                          labelText: 'Amount (\$)',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: selectedType,
                        decoration: const InputDecoration(
                          labelText: 'Type',
                          border: OutlineInputBorder(),
                        ),
                        items: ['Merit-based', 'Need-based', 'Athletic', 'Academic']
                            .map((type) => DropdownMenuItem(
                                  value: type,
                                  child: Text(type),
                                ))
                            .toList(),
                        onChanged: (value) => setDialogState(() => selectedType = value!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: eligibilityController,
                  decoration: const InputDecoration(
                    labelText: 'Eligibility Requirements',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: deadlineController,
                  decoration: const InputDecoration(
                    labelText: 'Application Deadline',
                    border: OutlineInputBorder(),
                    hintText: 'March 15, 2024',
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
                if (nameController.text.trim().isNotEmpty) {
                  final scholarship = Scholarship(
                    name: nameController.text.trim(),
                    type: selectedType,
                    amount: int.tryParse(amountController.text) ?? 0,
                    eligibility: eligibilityController.text.trim(),
                    deadline: deadlineController.text.trim(),
                  );
                  setState(() => _scholarships.add(scholarship));
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddDeadlineDialog() {
    final nameController = TextEditingController();
    final dateController = TextEditingController();
    String selectedType = 'Regular';
    bool isPriority = false;
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Deadline'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Deadline Name',
                  border: OutlineInputBorder(),
                  hintText: 'Regular Admission',
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: dateController,
                decoration: const InputDecoration(
                  labelText: 'Date',
                  border: OutlineInputBorder(),
                  hintText: 'January 15, 2024',
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedType,
                decoration: const InputDecoration(
                  labelText: 'Type',
                  border: OutlineInputBorder(),
                ),
                items: ['Regular', 'Early Action', 'Early Decision', 'Rolling']
                    .map((type) => DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        ))
                    .toList(),
                onChanged: (value) => setDialogState(() => selectedType = value!),
              ),
              const SizedBox(height: 16),
              CheckboxListTile(
                title: const Text('Priority Deadline'),
                value: isPriority,
                onChanged: (value) => setDialogState(() => isPriority = value!),
                controlAffinity: ListTileControlAffinity.leading,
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
                if (nameController.text.trim().isNotEmpty) {
                  final deadline = Deadline(
                    name: nameController.text.trim(),
                    date: dateController.text.trim(),
                    type: selectedType,
                    isPriority: isPriority,
                  );
                  setState(() => _deadlines.add(deadline));
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddHousingDialog() {
    final typeController = TextEditingController();
    final capacityController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Housing Option'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: typeController,
              decoration: const InputDecoration(
                labelText: 'Housing Type',
                border: OutlineInputBorder(),
                hintText: 'Dormitory, Apartment, etc.',
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: capacityController,
              decoration: const InputDecoration(
                labelText: 'Capacity',
                border: OutlineInputBorder(),
                hintText: 'Number of students',
              ),
              keyboardType: TextInputType.number,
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
              if (typeController.text.trim().isNotEmpty) {
                setState(() {
                  _housing[typeController.text.trim()] = 
                      int.tryParse(capacityController.text) ?? 0;
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showAddAthleticsDialog() {
    final sportController = TextEditingController();
    final divisionController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Athletic Program'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: sportController,
              decoration: const InputDecoration(
                labelText: 'Sport Name',
                border: OutlineInputBorder(),
                hintText: 'Basketball, Football, etc.',
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: divisionController,
              decoration: const InputDecoration(
                labelText: 'Division/League',
                border: OutlineInputBorder(),
                hintText: 'Division I, NCAA, etc.',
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
              if (sportController.text.trim().isNotEmpty) {
                setState(() {
                  _athletics[sportController.text.trim()] = 
                      divisionController.text.trim();
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete University'),
        content: const Text('Are you sure you want to delete this university? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                //await _controller.deleteUniversity();
                _showSuccessSnackBar('University deleted successfully');
                await _loadUserUniversity();
              } catch (e) {
                _showErrorSnackBar('Failed to delete university: $e');
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}