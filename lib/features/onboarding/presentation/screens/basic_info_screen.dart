import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/widgets/auth_field.dart';

class BasicInfoScreen extends ConsumerStatefulWidget {
  const BasicInfoScreen({super.key});

  @override
  ConsumerState<BasicInfoScreen> createState() => _BasicInfoScreenState();
}

class _BasicInfoScreenState extends ConsumerState<BasicInfoScreen> {
  int _currentStep = 0;
  final int _totalSteps = 6;

  // Controllers
  final _gradeController = TextEditingController();
  final _schoolController = TextEditingController();
  final _marksController = TextEditingController();
  final _cityController = TextEditingController();
  
  String _selectedStream = 'Science';
  final _curiosityController = TextEditingController();
  final _parentEmailController = TextEditingController();

  String _mbtiResult = 'INTJ'; // Default or calculated later
  bool _enableParentalOversight = false;

  void _nextStep() {
    if (_currentStep < _totalSteps - 1) {
      setState(() => _currentStep++);
    } else {
      // Finish Onboarding
      _completeOnboardingAndGoHome();
    }
  }

  Future<void> _completeOnboardingAndGoHome() async {
    await ref.read(authControllerProvider.notifier).completeOnboarding(
      grade: _gradeController.text.trim(),
      schoolName: _schoolController.text.trim(),
      marks: _marksController.text.trim(),
      interestField: _selectedStream,
      curiosityField: _curiosityController.text.trim(),
      mbtiProfile: _mbtiResult,
      city: _cityController.text.trim(),
      parentEmail: _enableParentalOversight ? _parentEmailController.text.trim() : null,
    );

    // Redirection happens automatically via Router when authStateChanges
  }

  @override
  void dispose() {
    _gradeController.dispose();
    _schoolController.dispose();
    _marksController.dispose();
    _cityController.dispose();
    _curiosityController.dispose();
    _parentEmailController.dispose();
    super.dispose();
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listen for auth errors
    ref.listen<AuthState>(authControllerProvider, (previous, next) {
      if (next.error != null && next.error != previous?.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error!),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
          onPressed: () => context.go('/index-one'),
        ),
      ),
      extendBodyBehindAppBar: true,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Progress Bar
              Container(
                height: 6,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.glassBorder),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: (_currentStep + 1) / _totalSteps,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ).animate().scaleX(begin: 0, duration: 500.ms, curve: Curves.easeOut),
              ),
              const SizedBox(height: 12),
              Text(
                'STEP ${_currentStep + 1} OF $_totalSteps',
                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 2),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              
              // Dynamic Content
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                       position: Tween<Offset>(begin: const Offset(0.05, 0), end: Offset.zero).animate(anim),
                       child: child,
                    ),
                  ),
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
                      child: Text(
                        'BACK', 
                        style: TextStyle(color: Colors.white.withOpacity(0.3), fontWeight: FontWeight.w800, fontSize: 13, letterSpacing: 1),
                      ),
                    )
                  else
                    const SizedBox.shrink(),
                  
                  Container(
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                         BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: _nextStep,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: ref.watch(authControllerProvider).isLoading 
                        ? const SizedBox(
                            height: 20, 
                            width: 20, 
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                          )
                        : Text(
                            _currentStep == _totalSteps - 1 ? 'FINISH' : 'CONTINUE',
                            style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1, color: Colors.white, fontSize: 14),
                          ),
                    ),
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
          title: 'ACADEMIC DETAILS',
          subtitle: 'Tell us about your current academics',
          child: Column(
            children: [
              AuthField(
                controller: _gradeController,
                label: 'GRADE / CLASS (E.G. 10TH, 12TH)',
                icon: Icons.school_outlined,
              ),
              const SizedBox(height: 16),
              AuthField(
                controller: _schoolController,
                label: 'SCHOOL / COLLEGE NAME',
                icon: Icons.location_city_outlined,
              ),
              const SizedBox(height: 16),
              AuthField(
                controller: _marksController,
                label: 'RECENT MARKS/PERCENTAGE',
                icon: Icons.percent_rounded,
              ),
              const SizedBox(height: 16),
              AuthField(
                controller: _cityController,
                label: 'CITY',
                icon: Icons.map_outlined,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.glassBorder),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedStream,
                    isExpanded: true,
                    dropdownColor: AppColors.surface,
                    icon: const Icon(Icons.arrow_drop_down, color: AppColors.primary),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16),
                    items: ['Science', 'Commerce', 'Arts', 'Undecided']
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedStream = v!),
                  ),
                ),
              ),
            ],
          ),
        );
      case 1:
        return _buildStep(
          title: 'ONE MORE THING 🤔',
          subtitle: 'Outside of school, what are you most curious about?',
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.05), shape: BoxShape.circle),
                child: const Icon(Icons.lightbulb_outline_rounded, size: 60, color: AppColors.primary),
              ),
              const SizedBox(height: 32),
              AuthField(
                controller: _curiosityController,
                label: 'E.G. SPACE, GAMING, STARTUPS, SPORTS...',
                icon: Icons.explore_outlined,
              ),
            ],
          ),
        );
      case 2:
        return _buildStep(
          title: 'PERSONALITY PROFILING',
          subtitle: 'A quick ML-powered personality check',
          child: Column(
            children: [
              const Text(
                'We use a simple quiz to understand how you think. Select the option that describes you best:',
                style: TextStyle(color: AppColors.textSecondary, height: 1.5),
              ),
              const SizedBox(height: 32),
              ListTile(
                title: const Text('I prefer to plan everything in advance', style: TextStyle(color: Colors.white)),
                leading: Radio<String>(
                  value: 'INTJ',
                  groupValue: _mbtiResult,
                  onChanged: (v) => setState(() => _mbtiResult = v!),
                  activeColor: AppColors.primary,
                ),
              ),
              ListTile(
                title: const Text('I prefer to act spontaneously', style: TextStyle(color: Colors.white)),
                leading: Radio<String>(
                  value: 'ENFP',
                  groupValue: _mbtiResult,
                  onChanged: (v) => setState(() => _mbtiResult = v!),
                  activeColor: AppColors.primary,
                ),
              ),
              ListTile(
                title: const Text('I rely on facts and logic', style: TextStyle(color: Colors.white)),
                leading: Radio<String>(
                  value: 'ISTJ',
                  groupValue: _mbtiResult,
                  onChanged: (v) => setState(() => _mbtiResult = v!),
                  activeColor: AppColors.primary,
                ),
              ),
            ],
          ),
        );
      case 3:
        return _buildStep(
          title: 'PARENT/GUARDIAN OVERVIEW',
          subtitle: 'Optional oversight for underage students',
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Enable Parent/Guardian Mode', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                subtitle: const Text('Send career reports and progress to your parent.', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                value: _enableParentalOversight,
                activeColor: AppColors.primary,
                onChanged: (v) => setState(() => _enableParentalOversight = v),
              ),
              if (_enableParentalOversight) ...[
                const SizedBox(height: 24),
                AuthField(
                  controller: _parentEmailController,
                  label: 'PARENT EMAIL ADDRESS',
                  icon: Icons.email_rounded,
                ),
              ]
            ],
          ),
        );
      case 4:
        return _buildStep(
          title: 'AI CAREER DISCOVERY',
          subtitle: 'Ready to find your perfect career path?',
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.glassBorder),
                ),
                child: const Icon(Icons.psychology_outlined, size: 80, color: AppColors.primary),
              ),
              const SizedBox(height: 48),
              const Text(
                'PathwayIQ will now recommend personalised career tracks based on your interests, curiosity, and academic level.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.white70, height: 1.6, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        );
      case 5:
        return _buildStep(
          title: 'ALL SET! 🎉',
          subtitle: 'Your PathwayIQ profile is ready.',
          child: Center(
            child: Column(
              children: [
                const Icon(Icons.check_circle_outline_rounded, size: 100, color: AppColors.success),
                const SizedBox(height: 32),
                const Text(
                  'OPEN THE BOT TAB TO START YOUR CAREER DISCOVERY SESSION WITH PATHWAYIQ!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, height: 1.6, fontWeight: FontWeight.w600, fontSize: 13),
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
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -1),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: TextStyle(fontSize: 15, color: Colors.white.withOpacity(0.4), fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 48),
        child,
      ],
    );
  }
}
