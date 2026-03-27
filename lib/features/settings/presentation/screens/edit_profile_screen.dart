import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/colors.dart';
import '../../../auth/presentation/widgets/auth_field.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _nameController = TextEditingController();
  final _gradeController = TextEditingController();
  final _schoolController = TextEditingController();
  final _goalController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(authStateChangesProvider).value;
      if (user != null) {
        _nameController.text = user.name;
        _gradeController.text = user.grade ?? '';
        _schoolController.text = user.schoolName ?? '';
        _goalController.text = user.interestField ?? '';
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _gradeController.dispose();
    _schoolController.dispose();
    _goalController.dispose();
    super.dispose();
  }

  void _saveProfile() async {
    final authController = ref.read(authControllerProvider.notifier);
    await authController.updateProfile(
      name: _nameController.text.trim(),
      grade: _gradeController.text.trim(),
      schoolName: _schoolController.text.trim(),
      interestField: _goalController.text.trim(),
    );

    if (!mounted) return;
    
    final error = ref.read(authControllerProvider).error;
    if (error == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile Updated Successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Update failed: $error'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Edit Profile'),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: Theme.of(context).iconTheme.color),
          onPressed: () => context.go('/index-one'),
        ),
        actions: [
          TextButton(
            onPressed: _saveProfile,
            child: const Text('Save', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Stack(
                children: [
                   Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Theme.of(context).cardTheme.color,
                        border: Border.all(color: AppColors.primary, width: 2),
                      ),
                      child: const Icon(Icons.person, size: 50, color: AppColors.textSecondaryLight),
                    ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            
            _buildSectionTitle(context, 'Personal Details'),
            const SizedBox(height: 16),
            AuthField(
              controller: _nameController,
              label: 'Full Name',
              icon: Icons.person_outline,
            ),
            
            const SizedBox(height: 32),
            _buildSectionTitle(context, 'Academic Info'),
            const SizedBox(height: 16),
            AuthField(
              controller: _gradeController,
              label: 'Grade / Class',
              icon: Icons.school_outlined,
            ),
            const SizedBox(height: 16),
            AuthField(
              controller: _schoolController,
              label: 'School / College',
              icon: Icons.location_city_outlined,
            ),

            const SizedBox(height: 32),
            _buildSectionTitle(context, 'Career Goals'),
            const SizedBox(height: 16),
             AuthField(
              controller: _goalController,
              label: 'Target Career',
              icon: Icons.flag_outlined,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).textTheme.titleLarge?.color,
      ),
    );
  }
}
