import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/theme/colors.dart';
import 'package:ai_career_guide/features/auth/presentation/widgets/auth_field.dart';

class BasicInfoScreen extends StatefulWidget {
  const BasicInfoScreen({super.key});

  @override
  State<BasicInfoScreen> createState() => _BasicInfoScreenState();
}

class _BasicInfoScreenState extends State<BasicInfoScreen> {
  int _currentStep = 0;
  final int _totalSteps = 4;

  // Controllers
  final _gradeController = TextEditingController();
  final _schoolController = TextEditingController();
  final _curiosityController = TextEditingController();

  void _nextStep() {
    if (_currentStep < _totalSteps - 1) {
      setState(() => _currentStep++);
    } else {
      // Finish Onboarding
      _completeOnboardingAndGoHome();
    }
  }

  Future<void> _completeOnboardingAndGoHome() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'hasCompletedOnboarding': true,
          'grade': _gradeController.text.trim(),
          'schoolName': _schoolController.text.trim(),
          'curiosityField': _curiosityController.text.trim(),
        }, SetOptions(merge: true));
      }
    } catch (_) {
      // Ignore errors here; navigation can still continue
    }

    if (!mounted) return;
    context.go('/quiz/intro');
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.go('/index-one'),
        ),
      ),
      extendBodyBehindAppBar: true,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              // Progress Bar
              LinearProgressIndicator(
                value: (_currentStep + 1) / _totalSteps,
                backgroundColor: Colors.grey.shade200,
                color: AppColors.neonCyan,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 32),
              
              // Dynamic Content
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _buildStepContent(_currentStep),
                ),
              ),

              // Navigation Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_currentStep > 0)
                    TextButton(
                      onPressed: _prevStep,
                      child: const Text('Back', style: TextStyle(color: AppColors.textSecondaryLight)),
                    )
                  else
                    const SizedBox.shrink(),
                  
                  ElevatedButton(
                    onPressed: _nextStep,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(_currentStep == _totalSteps - 1 ? 'Finish' : 'Next'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepContent(int step) {
    switch (step) {
      case 0:
        return _buildStep(
          title: 'Academic Details',
          subtitle: 'What grade are you currently in?',
          child: Column(
            children: [
              AuthField(
                controller: _gradeController,
                label: 'Grade / Class (e.g., 10th, 12th)',
                icon: Icons.school_outlined,
              ),
              const SizedBox(height: 16),
              AuthField(
                controller: _schoolController,
                label: 'School / College Name',
                icon: Icons.location_city_outlined,
              ),
            ],
          ),
        );
      case 1:
        return _buildStep(
          title: 'One More Thing 🤔',
          subtitle: 'Outside of school, what are you most curious about?',
          child: Column(
            children: [
              const Icon(Icons.lightbulb_outline, size: 60, color: AppColors.neonGold),
              const SizedBox(height: 20),
              AuthField(
                controller: _curiosityController,
                label: 'e.g. Space, Gaming, Startups, Sports...',
                icon: Icons.explore_outlined,
              ),
              const SizedBox(height: 12),
              const Text(
                'This helps PathwayIQ find career paths that truly fit you — not just your grades.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.textSecondaryLight, height: 1.5),
              ),
            ],
          ),
        );
      case 2:
        return _buildStep(
          title: 'AI Career Discovery',
          subtitle: 'Ready to find your perfect career path?',
          child: Column(
            children: [
              const Icon(Icons.psychology_outlined, size: 80, color: AppColors.primary),
              const SizedBox(height: 24),
              const Text(
                'PathwayIQ will now recommend 3 personalised career tracks based on your interests, curiosity, and academic level.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: AppColors.textSecondaryLight, height: 1.5),
              ),
            ],
          ),
        );
      case 3:
        return _buildStep(
          title: 'All Set! 🎉',
          subtitle: 'Your PathwayIQ profile is ready.',
          child: const Center(
            child: Column(
              children: [
                Icon(Icons.check_circle_outline, size: 100, color: AppColors.neonGreen),
                SizedBox(height: 16),
                Text(
                  'Open the Bot tab to start your career discovery session with PathwayIQ!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondaryLight, height: 1.5),
                ),
              ],
            ),
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildStep({required String title, required String subtitle, required Widget child}) {
    return Column(
      key: ValueKey(title),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.headlineMedium?.color),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 16, color: AppColors.textSecondaryLight),
        ),
        const SizedBox(height: 48),
        child,
      ],
    );
  }
}
