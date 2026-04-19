import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../../core/theme/colors.dart';
import '../../../../auth/presentation/widgets/auth_field.dart';
import '../../../../directory/domain/entities/course_entity.dart';
import '../../../../directory/presentation/providers/directory_provider.dart';

class AddCourseForm extends ConsumerStatefulWidget {
  const AddCourseForm({super.key});

  @override
  ConsumerState<AddCourseForm> createState() => _AddCourseFormState();
}

class _AddCourseFormState extends ConsumerState<AddCourseForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _durationController = TextEditingController();
  final _eligibilityController = TextEditingController();
  final _salaryController = TextEditingController(); // e.g., "5-7 LPA"
  final _salaryValueController = TextEditingController(); // e.g., "7"
  final _docsController = TextEditingController(); // e.g., "Marksheet, ID, Photo"
  String _selectedStream = 'Science';
  String _selectedTrack = 'Engineering';

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _durationController.dispose();
    _eligibilityController.dispose();
    _salaryController.dispose();
    _salaryValueController.dispose();
    _docsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      try {
        final docs = _docsController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
        final newCourse = CourseEntity(
          id: '',
          name: _nameController.text.trim(),
          description: _descController.text.trim(),
          duration: _durationController.text.trim(),
          eligibility: _eligibilityController.text.trim(),
          averageSalary: _salaryController.text.trim(),
          averageSalaryValue: int.tryParse(_salaryValueController.text.trim()) ?? 0,
          stream: _selectedStream,
          careerTrack: _selectedTrack,
          requiredDocuments: docs,
          alumniStories: const [],
        );

        await ref.read(directoryRepositoryProvider).addCourse(newCourse);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Course added successfully!')),
          );
          context.pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'NEW COURSE',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 2, color: Colors.white),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        physics: const BouncingScrollPhysics(),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: AppColors.glassBorder),
                ),
                child: Column(
                  children: [
                    AuthField(
                      controller: _nameController,
                      label: 'Course Name',
                      icon: Icons.auto_stories_rounded,
                    ),
                    const SizedBox(height: 20),
                    AuthField(
                      controller: _descController,
                      label: 'Description',
                      icon: Icons.description_rounded,
                    ),
                    const SizedBox(height: 20),
                    AuthField(
                      controller: _durationController,
                      label: 'Duration',
                      icon: Icons.timer_rounded,
                    ),
                    const SizedBox(height: 20),
                    AuthField(
                      controller: _eligibilityController,
                      label: 'Eligibility',
                      icon: Icons.check_circle_rounded,
                    ),
                    const SizedBox(height: 20),
                    AuthField(
                      controller: _salaryController,
                      label: 'Avg Salary (Display Text)',
                      icon: Icons.monetization_on_rounded,
                    ),
                    const SizedBox(height: 20),
                    AuthField(
                      controller: _salaryValueController,
                      label: 'Avg Salary (Numeric for filters)',
                      icon: Icons.numbers_rounded,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 20),
                    AuthField(
                      controller: _docsController,
                      label: 'Required Documents (comma separated)',
                      icon: Icons.file_present_rounded,
                    ),
                    const SizedBox(height: 20),
                    _buildStreamDropdown(),
                    const SizedBox(height: 20),
                    _buildTrackDropdown(),
                  ],
                ),
              ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1),
              const SizedBox(height: 40),
              Container(
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))
                  ],
                ),
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: const Text('SAVE COURSE', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                ),
              ).animate().fadeIn(delay: 200.ms),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStreamDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 12, bottom: 8),
          child: Text('Career Stream', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedStream,
              dropdownColor: AppColors.surface,
              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary),
              isExpanded: true,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              items: ['Science', 'Commerce', 'Arts', 'General'].map((stream) {
                return DropdownMenuItem(value: stream, child: Text(stream));
              }).toList(),
              onChanged: (val) => setState(() => _selectedStream = val!),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTrackDropdown() {
    final tracks = ['Engineering', 'Medical', 'Management', 'Accounting', 'Design', 'Legal', 'Social Care', 'Environmental', 'Content', 'Other'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 12, bottom: 8),
          child: Text('Career Track', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedTrack,
              dropdownColor: AppColors.surface,
              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary),
              isExpanded: true,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              items: tracks.map((track) {
                return DropdownMenuItem(value: track, child: Text(track));
              }).toList(),
              onChanged: (val) => setState(() => _selectedTrack = val!),
            ),
          ),
        ),
      ],
    );
  }
}
