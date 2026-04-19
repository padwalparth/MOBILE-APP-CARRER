import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/colors.dart';
import '../providers/shortlist_provider.dart';

class ShortlistGeneratorScreen extends ConsumerStatefulWidget {
  const ShortlistGeneratorScreen({super.key});

  @override
  ConsumerState<ShortlistGeneratorScreen> createState() => _ShortlistGeneratorScreenState();
}

class _ShortlistGeneratorScreenState extends ConsumerState<ShortlistGeneratorScreen> {
  final _careerController = TextEditingController();
  final _profileController = TextEditingController();
  final _locationController = TextEditingController();
  Timer? _debounce;
  bool _liveMode = false;

  @override
  void initState() {
    super.initState();
    _careerController.addListener(_onInputChanged);
    _profileController.addListener(_onInputChanged);
    _locationController.addListener(_onInputChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _careerController.dispose();
    _profileController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _onInputChanged() {
    if (!_liveMode) return;
    
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 1500), () {
      if (_careerController.text.isNotEmpty) {
        ref.read(shortlistProvider.notifier).generateShortlist(
          careerGoal: _careerController.text,
          academicProfile: _profileController.text,
          locationPreference: _locationController.text,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(shortlistProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'College Shortlist AI',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: Colors.white),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () {
            ref.read(shortlistProvider.notifier).reset();
            context.pop();
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.colleges.isEmpty && !state.isLoading) ...[
              _buildForm(),
            ] else if (state.isLoading) ...[
              _buildLoadingState(),
            ] else ...[
              _buildResults(state),
            ],
            if (state.error != null) _buildError(state.error!),
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Target your dream education with precision.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, color: Colors.white70, height: 1.5),
        ).animate().fadeIn().slideY(begin: 0.1),
        const SizedBox(height: 40),
        _buildTextField(
          controller: _careerController,
          label: 'CAREER GOAL',
          hint: 'e.g. Master in Data Science, Pilot Training...',
          icon: Icons.flag_rounded,
        ),
        const SizedBox(height: 24),
        _buildTextField(
          controller: _profileController,
          label: 'ACADEMIC PROFILE',
          hint: 'e.g. 9.2 CGPA in CS, Grade 12 (90%) Science...',
          icon: Icons.school_rounded,
        ),
        const SizedBox(height: 24),
        _buildTextField(
          controller: _locationController,
          label: 'LOCATION PREFERENCE',
          hint: 'e.g. Germany, USA, Mumbai, Global...',
          icon: Icons.location_on_rounded,
        ),
        const SizedBox(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('LIVE RERANKING', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1)),
                Text('Update results as you type', style: TextStyle(color: Colors.white24, fontSize: 9)),
              ],
            ),
            Switch(
              value: _liveMode,
              onChanged: (val) => setState(() => _liveMode = val),
              activeColor: AppColors.primary,
            ),
          ],
        ),
        const SizedBox(height: 32),
        ElevatedButton(
          onPressed: () {
            ref.read(shortlistProvider.notifier).generateShortlist(
              careerGoal: _careerController.text,
              academicProfile: _profileController.text,
              locationPreference: _locationController.text,
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.black,
            minimumSize: const Size(double.infinity, 64),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          ),
          child: const Text('GENERATE MY SHORTLIST', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
        ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 60),
          const CircularProgressIndicator(color: AppColors.primary),
          const SizedBox(height: 32),
          const Text(
            'Analyzing global college data...',
            style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600),
          ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 1.5.seconds),
        ],
      ),
    );
  }

  Widget _buildResults(ShortlistState state) {
    // Group colleges by Tier
    final sTier = <ShortlistedCollege>[];
    final aTier = <ShortlistedCollege>[];
    final bTier = <ShortlistedCollege>[];

    for (var c in state.colleges) {
      final score = int.tryParse(c.matchScore.replaceAll('%', '')) ?? 0;
      if (score >= 90) {
        sTier.add(c);
      } else if (score >= 80) {
        aTier.add(c);
      } else {
        bTier.add(c);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'COLLEGE TIER LIST',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: AppColors.primary, letterSpacing: 2),
            ),
            IconButton(
              icon: const Icon(Icons.refresh_rounded, color: AppColors.primary, size: 20),
              onPressed: () => ref.read(shortlistProvider.notifier).reset(),
            ),
          ],
        ),
        const SizedBox(height: 24),
        if (sTier.isNotEmpty) ...[
          _buildTierHeader('S - TIER', AppColors.success, 'Best possible matches for your profile'),
          const SizedBox(height: 16),
          ...sTier.map((c) => _buildCollegeCard(c, AppColors.success)),
          const SizedBox(height: 32),
        ],
        if (aTier.isNotEmpty) ...[
          _buildTierHeader('A - TIER', AppColors.primary, 'Strong matches with high potential'),
          const SizedBox(height: 16),
          ...aTier.map((c) => _buildCollegeCard(c, AppColors.primary)),
          const SizedBox(height: 32),
        ],
        if (bTier.isNotEmpty) ...[
          _buildTierHeader('B - TIER', AppColors.accent, 'Viable options with moderate compatibility'),
          const SizedBox(height: 16),
          ...bTier.map((c) => _buildCollegeCard(c, AppColors.accent)),
          const SizedBox(height: 32),
        ],
      ],
    );
  }

  Widget _buildTierHeader(String title, Color color, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                title,
                style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 12),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                subtitle.toUpperCase(),
                style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontWeight: FontWeight.w900, fontSize: 9, letterSpacing: 1),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCollegeCard(ShortlistedCollege c, Color themeColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: themeColor.withValues(alpha: 0.2), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.name,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on_rounded, size: 12, color: AppColors.primary),
                        const SizedBox(width: 4),
                        Text(
                          c.location,
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    const Text('MATCH', style: TextStyle(color: AppColors.success, fontSize: 8, fontWeight: FontWeight.w900)),
                    Text(c.matchScore, style: const TextStyle(color: AppColors.success, fontSize: 16, fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white12),
          const SizedBox(height: 16),
          Text(
            c.specialization,
            style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w800, fontSize: 13),
          ),
          const SizedBox(height: 8),
          Text(
            c.why,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 14, height: 1.5),
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.1);
  }

  Widget _buildError(String error) {
    return Container(
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(error, style: const TextStyle(color: AppColors.error)),
    );
  }

  Widget _buildTextField({required TextEditingController controller, required String label, required String hint, required IconData icon}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: Colors.white38, letterSpacing: 1.5),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: TextField(
            controller: controller,
            style: const TextStyle(
              color: Colors.black, 
              fontSize: 15
            ),
            cursorColor: AppColors.primary,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Colors.black.withOpacity(0.3)),
              prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(20),
            ),
          ),
        ),
      ],
    );
  }
}
