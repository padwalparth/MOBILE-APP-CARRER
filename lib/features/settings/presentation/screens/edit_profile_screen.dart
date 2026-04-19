import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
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
  final _cityController = TextEditingController();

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
        _cityController.text = user.city ?? '';
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _gradeController.dispose();
    _schoolController.dispose();
    _goalController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  void _saveProfile() async {
    final authController = ref.read(authControllerProvider.notifier);
    await authController.updateProfile(
      name: _nameController.text.trim(),
      grade: _gradeController.text.trim(),
      schoolName: _schoolController.text.trim(),
      interestField: _goalController.text.trim(),
      city: _cityController.text.trim(),
    );

    if (!mounted) return;
    
    final error = ref.read(authControllerProvider).error;
    if (error == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile Updated Successfully!', style: TextStyle(fontWeight: FontWeight.w700)),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Update failed: $error', style: const TextStyle(fontWeight: FontWeight.w700)),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          'EDIT PROFILE',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: Colors.white, letterSpacing: 2),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
          onPressed: () => context.pop(),
        ),
        actions: [
          TextButton(
            onPressed: _saveProfile,
            child: const Text('SAVE', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                   Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.surface,
                        border: Border.all(color: AppColors.primary.withOpacity(0.5), width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.2),
                            blurRadius: 30,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Icon(Icons.person_rounded, size: 50, color: Colors.white.withOpacity(0.2)),
                    ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white24),
                    ),
                    child: const Icon(Icons.camera_alt_rounded, size: 16, color: Colors.white),
                  ),
                ],
              ).animate().fadeIn(duration: 600.ms).scale(begin: const Offset(0.9, 0.9)),
            ),
            const SizedBox(height: 48),
            
            _buildSectionTitle('PERSONAL DETAILS'),
            const SizedBox(height: 20),
            AuthField(
              controller: _nameController,
              label: 'FULL NAME',
              icon: Icons.person_outline_rounded,
            ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),
            
            const SizedBox(height: 40),
            _buildSectionTitle('ACADEMIC INFO'),
            const SizedBox(height: 20),
            AuthField(
              controller: _gradeController,
              label: 'GRADE / CLASS',
              icon: Icons.school_outlined,
            ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
            const SizedBox(height: 16),
            AuthField(
              controller: _schoolController,
              label: 'SCHOOL / COLLEGE',
              icon: Icons.location_city_outlined,
            ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),
            const SizedBox(height: 16),
            AuthField(
              controller: _cityController,
              label: 'CITY',
              icon: Icons.map_outlined,
            ).animate().fadeIn(delay: 350.ms).slideY(begin: 0.1),

            const SizedBox(height: 40),
            _buildSectionTitle('CAREER GOALS'),
            const SizedBox(height: 20),
             AuthField(
              controller: _goalController,
              label: 'TARGET CAREER',
              icon: Icons.flag_outlined,
            ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),
            
            const SizedBox(height: 60),
            ElevatedButton(
              onPressed: _saveProfile,
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.zero,
                backgroundColor: Colors.transparent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                elevation: 0,
              ),
              child: Ink(
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))
                  ],
                ),
                child: Container(
                  height: 60,
                  alignment: Alignment.center,
                  child: const Text(
                    'UPDATE PROFILE',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1.5),
                  ),
                ),
              ),
            ).animate().fadeIn(delay: 500.ms),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w900,
        color: AppColors.primary.withOpacity(0.8),
        letterSpacing: 2,
      ),
    );
  }
}
