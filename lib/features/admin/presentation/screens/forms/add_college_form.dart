import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../../core/theme/colors.dart';
import '../../../../auth/presentation/widgets/auth_field.dart';
import '../../../../directory/domain/entities/college_entity.dart';
import '../../../../directory/presentation/providers/directory_provider.dart';

class AddCollegeForm extends ConsumerStatefulWidget {
  const AddCollegeForm({super.key});

  @override
  ConsumerState<AddCollegeForm> createState() => _AddCollegeFormState();
}

class _AddCollegeFormState extends ConsumerState<AddCollegeForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _affiliationController = TextEditingController();
  final _websiteController = TextEditingController();
  final _ratingController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _affiliationController.dispose();
    _websiteController.dispose();
    _ratingController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      try {
        final newCollege = CollegeEntity(
          id: '',
          name: _nameController.text.trim(),
          location: _locationController.text.trim(),
          affiliation: _affiliationController.text.trim(),
          rating: double.tryParse(_ratingController.text.trim()) ?? 0.0,
          website: _websiteController.text.trim(),
        );

        await ref.read(directoryRepositoryProvider).addCollege(newCollege);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('College added successfully!')),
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
          'NEW COLLEGE',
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
                      label: 'College Name',
                      icon: Icons.school_rounded,
                    ),
                    const SizedBox(height: 20),
                    AuthField(
                      controller: _locationController,
                      label: 'Location',
                      icon: Icons.location_on_rounded,
                    ),
                    const SizedBox(height: 20),
                    AuthField(
                      controller: _affiliationController,
                      label: 'Affiliation',
                      icon: Icons.verified_rounded,
                    ),
                    const SizedBox(height: 20),
                    AuthField(
                      controller: _ratingController,
                      label: 'Rating',
                      icon: Icons.stars_rounded,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 20),
                    AuthField(
                      controller: _websiteController,
                      label: 'Website URL',
                      icon: Icons.language_rounded,
                    ),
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
                  child: const Text('SAVE INSTITUTION', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                ),
              ).animate().fadeIn(delay: 200.ms),
            ],
          ),
        ),
      ),
    );
  }
}
