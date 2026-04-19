import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:ai_career_guide/core/theme/colors.dart';
import 'package:ai_career_guide/features/auth/presentation/providers/auth_provider.dart';
import 'package:ai_career_guide/l10n/app_localizations.dart';
import 'package:ai_career_guide/features/roadmap/presentation/providers/roadmap_provider.dart';
import 'package:ai_career_guide/features/counselor/presentation/widgets/user_counselor_card.dart';
import 'package:ai_career_guide/features/bot/data/sources/career_data.dart';
import 'package:ai_career_guide/features/bot/domain/entities/chat_message.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateChangesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: authState.when(
        data: (user) {
          final userName = user?.name ?? 'Explorer';
          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                expandedHeight: 240.0,
                floating: false,
                pinned: true,
                stretch: true,
                backgroundColor: AppColors.background,
                elevation: 0,
                flexibleSpace: FlexibleSpaceBar(
                  stretchModes: const [StretchMode.zoomBackground],
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.primary.withOpacity(0.15),
                              AppColors.background,
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        top: -50,
                        right: -50,
                        child: Container(
                          width: 250,
                          height: 250,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primary.withOpacity(0.08),
                          ),
                        ).animate().fade(duration: 800.ms).scale(begin: const Offset(0.8, 0.8)),
                      ),
                      
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLocalizations.of(context)!.goodMorning.toUpperCase(),
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2,
                              ),
                            ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.2),
                            const SizedBox(height: 8),
                            Text(
                              userName.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -1,
                              ),
                            ).animate().fadeIn(delay: 400.ms).slideX(begin: -0.1),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  Container(
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withOpacity(0.05)),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.notifications_none_rounded, color: Colors.white, size: 20),
                      onPressed: () => context.push('/notifications'),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.only(right: 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withOpacity(0.05)),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.logout_rounded, color: Colors.white, size: 20),
                      onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
                    ),
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildMotivationCard(context).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1),
                      const SizedBox(height: 32),
                      
                      _buildJourneyProgress(context, ref).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
                      
                      const SizedBox(height: 24),
                      const UserCounselorCard(),
                      const SizedBox(height: 48),
                      
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'QUICK ACTIONS',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text('EXPLORE', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 1)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      
                      _buildActionGrid(context),
                      
                      const SizedBox(height: 40),
                      _buildPersonalizedGuidance(context, user?.grade).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),
                      
                      const SizedBox(height: 40),
                      const Text(
                        'RECOMMENDED PATHS',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 170,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          children: CareerData.allTracks.take(3).map((track) {
                            return _buildRecommendationCard(context, track);
                          }).toList(),
                        ),
                      ).animate().fadeIn(delay: 500.ms),
                      const SizedBox(height: 40),
                      
                      const Text(
                        'AI POWERED TOOLS',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildToolsSection(context).animate().fadeIn(delay: 600.ms),
                      
                      const SizedBox(height: 60),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (err, stack) => Center(child: Text('Error: $err', style: const TextStyle(color: AppColors.error))),
      ),
    );
  }

  Widget _buildActionGrid(BuildContext context) {
     return Column(
       children: [
         Row(
           children: [
             Expanded(child: _buildActionCard(context, 'Directory', Icons.explore_rounded, AppColors.primary, '/main/directory')),
             const SizedBox(width: 16),
             Expanded(child: _buildActionCard(context, 'Roadmap', Icons.map_rounded, AppColors.accent, '/roadmap')),
           ],
         ),
         const SizedBox(height: 16),
         Row(
           children: [
             Expanded(child: _buildActionCard(context, 'AI Assistant', Icons.auto_awesome_rounded, AppColors.primary, '/bot')),
             const SizedBox(width: 16),
             Expanded(child: _buildActionCard(context, 'Career Quiz', Icons.psychology_rounded, Colors.purpleAccent, '/quiz/intro')),
           ],
         ),
         const SizedBox(height: 16),
         Row(
           children: [
             Expanded(child: _buildActionCard(context, 'Exams', Icons.assignment_rounded, Colors.orangeAccent, '/exams')),
             const SizedBox(width: 16),
             Expanded(child: _buildActionCard(context, 'Scholarships', Icons.school_rounded, Colors.teal, '/scholarship-scout')),
           ],
         ),
       ],
     );
  }

  Widget _buildMotivationCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.tips_and_updates_rounded, color: Colors.white, size: 16),
              ),
              const SizedBox(width: 12),
              const Text(
                'DAILY INSIGHT',
                style: TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.w900,
                  fontSize: 10,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            '"The only way to do great work is to love what you do."',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              letterSpacing: -0.5,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '— STEVE JOBS',
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(BuildContext context, String title, IconData icon, Color color, String route) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push(route),
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: AppColors.glassBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 20),
              Text(
                title.toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fade(duration: 400.ms).slideY(begin: 0.1, curve: Curves.easeOutQuad);
  }

  Widget _buildRecommendationCard(BuildContext context, CareerTrack track) {
    // Standardize category labels based on trackType
    final String category = track.trackType == 'common' ? 'POPULAR' : (track.trackType == 'emerging' ? 'HOT FIELD' : 'HYBRID');
    final Color color = track.id.contains('software') ? AppColors.primary : (track.id.contains('data') ? AppColors.accent : AppColors.success);

    return GestureDetector(
      onTap: () => context.push('/career-insight', extra: track),
      child: Container(
        width: 180,
        margin: const EdgeInsets.only(right: 16),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: AppColors.glassBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                category,
                style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.5),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '${track.name} ${track.emoji}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 14,
                height: 1.4,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            Row(
              children: [
                const Text(
                  'VIEW AI INSIGHTS',
                  style: TextStyle(color: AppColors.primary, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_ios_rounded, size: 10, color: AppColors.primary),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalizedGuidance(BuildContext context, String? grade) {
    final String normalizedGrade = (grade ?? '').toLowerCase();
    
    String title = 'EXPLORE YOUR FUTURE';
    String subtitle = 'Start your career journey with personalized AI insights.';
    List<Map<String, dynamic>> steps = [
      {'icon': Icons.search_rounded, 'text': 'Browse through Career Fields'},
      {'icon': Icons.auto_awesome_rounded, 'text': 'Ask AI for personalized advice'},
    ];

    if (normalizedGrade.contains('10')) {
      title = 'CLASS 10 STRATEGY';
      subtitle = 'Focused paths for secondary school students.';
      steps = [
        {'icon': Icons.biotech_rounded, 'text': 'Explore Science & Engineering'},
        {'icon': Icons.account_balance_rounded, 'text': 'Discover Commerce & Finance'},
        {'icon': Icons.palette_rounded, 'text': 'Check Design & Arts paths'},
      ];
    } else if (normalizedGrade.contains('12')) {
      title = 'CLASS 12 PEAK PERFORMANCE';
      subtitle = 'Navigating entrance exams and top colleges.';
      steps = [
        {'icon': Icons.event_available_rounded, 'text': 'Entrance Exam alerts (JEE/CET)'},
        {'icon': Icons.location_city_rounded, 'text': 'Top Government Colleges analysis'},
        {'icon': Icons.school_rounded, 'text': 'Degree vs. Skill-based paths'},
      ];
    }

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppColors.primary.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.primary, fontSize: 16, letterSpacing: 1),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 13, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 32),
          ...steps.map((step) => Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(step['icon'] as IconData, size: 16, color: AppColors.primary),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Text(
                    step['text'] as String,
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildToolsSection(BuildContext context) {
    final tools = [
      {'title': 'Resume', 'icon': Icons.description_rounded, 'color': AppColors.primary, 'route': '/resume-analyzer'},
      {'title': 'SOP Help', 'icon': Icons.edit_note_rounded, 'color': AppColors.secondary, 'route': '/sop-assistant'},
      {'title': 'Interview', 'icon': Icons.groups_rounded, 'color': AppColors.primary, 'route': '/interview-prep'},
      {'title': 'Shortlist', 'icon': Icons.list_alt_rounded, 'color': AppColors.accent, 'route': '/shortlist-generator'},
      {'title': 'Mirror', 'icon': Icons.face_retouching_natural_rounded, 'color': AppColors.accent, 'route': '/mood-mirror'},
      {'title': 'Notes', 'icon': Icons.note_alt_rounded, 'color': AppColors.success, 'route': '/smart-notes'},
      {'title': 'Vault', 'icon': Icons.folder_shared_rounded, 'color': Colors.orangeAccent, 'route': '/resource-vault'}
    ];

    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: tools.length,
        itemBuilder: (context, index) {
          final tool = tools[index];
          return _buildToolCard(
            context,
            tool['title'] as String,
            tool['icon'] as IconData,
            tool['color'] as Color,
            tool['route'] as String,
          );
        },
      ),
    );
  }

  Widget _buildToolCard(BuildContext context, String title, IconData icon, Color color, String route) {
    return GestureDetector(
      onTap: () => context.push(route),
      child: Container(
        width: 100,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              title.toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJourneyProgress(BuildContext context, WidgetRef ref) {
    final roadmapState = ref.watch(roadmapProvider);
    
    if (roadmapState.isLoading) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: const Center(child: Text('Loading Roadmap...', style: TextStyle(color: Colors.white54))),
      ).animate(onPlay: (controller) => controller.repeat(reverse: true)).fade(begin: 0.3, end: 1.0);
    }

    final progress = roadmapState.overallProgress;
    final totalSteps = roadmapState.milestones.length;
    final completedSteps = roadmapState.milestones.where((m) => roadmapState.effectiveStatus(m) == 'completed').length;
    final currentCareer = roadmapState.careerPath ?? 'Career Discovery';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppColors.glassBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'JOURNEY PROGRESS',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    currentCareer.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${(progress * 100).toInt()}%',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white.withOpacity(0.05),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(Icons.check_circle_outline_rounded, size: 14, color: Colors.white.withOpacity(0.4)),
              const SizedBox(width: 8),
              Text(
                '$completedSteps OF $totalSteps MILESTONES COMPLETED',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.4),
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => context.push('/roadmap'),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'VIEW STEPS',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
