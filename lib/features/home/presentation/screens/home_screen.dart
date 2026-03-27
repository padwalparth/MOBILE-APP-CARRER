import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

import 'package:ai_career_guide/l10n/app_localizations.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateChangesProvider);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: authState.when(
        data: (user) {
          final userName = user?.name ?? 'Student';
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 200.0,
                floating: false,
                pinned: true,
                backgroundColor: theme.scaffoldBackgroundColor,
                iconTheme: theme.iconTheme,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                       // Light Gradient or Solid Color
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.primary.withOpacity(0.05),
                              AppColors.secondary.withOpacity(0.05),
                            ],
                          ),
                        ),
                      ),
                      // Decorative Circles (Subtle)
                      Positioned(
                        top: -50,
                        right: -50,
                        child: Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                blurRadius: 60,
                                spreadRadius: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 20,
                        bottom: 20,
                        right: 20,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              AppLocalizations.of(context)!.goodMorning,
                              style: TextStyle(
                                color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7),
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              userName,
                              style: TextStyle(
                                color: theme.textTheme.bodyLarge?.color,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  IconButton(
                    icon: Icon(Icons.notifications_none_outlined, color: theme.iconTheme.color),
                    onPressed: () {
                       context.push('/notifications');
                    },
                  ),
                  IconButton(
                    icon: Icon(Icons.logout, color: theme.iconTheme.color),
                    onPressed: () {
                      ref.read(authControllerProvider.notifier).signOut();
                    },
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Motivation Card
                      _buildMotivationCard(context),
                      const SizedBox(height: 24),
                      
                      // Section Title
                      Text(
                        AppLocalizations.of(context)!.quickActions,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Grid
                      Row(
                        children: [
                          Expanded(
                            child: _buildActionCard(
                              context,
                              'Directory',
                              Icons.folder_open,
                              AppColors.primary,
                              '/main/directory',
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildActionCard(
                              context,
                              'Roadmap',
                              Icons.map_outlined,
                              AppColors.secondary,
                              '/roadmap',
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildActionCard(
                              context,
                              'Career Quiz',
                              Icons.psychology,
                              Colors.pinkAccent,
                              '/quiz/intro',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildActionCard(
                              context,
                              'AI Bot',
                              Icons.smart_toy_outlined,
                              AppColors.neonCyan,
                              '/bot',
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildActionCard(
                              context,
                              'Entrance Exams',
                              Icons.assignment_outlined,
                              Colors.orangeAccent,
                              '/exams',
                            ),
                          ),
                          Expanded(
                            child: _buildActionCard(
                              context,
                              'SOP Assistant',
                              Icons.description_outlined,
                              Colors.teal,
                              '/sop-assistant',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // EdgeX Tools Row 1
                      Row(
                        children: [
                          Expanded(
                            child: _buildActionCard(
                              context,
                              'Scholarship Scout',
                              Icons.school_outlined,
                              Colors.amber,
                              '/scholarship-scout',
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildActionCard(
                              context,
                              'Smart Notes',
                              Icons.note_alt_outlined,
                              AppColors.primary,
                              '/smart-notes',
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildActionCard(
                              context,
                              'Mood Mirror',
                              Icons.favorite_border_rounded,
                              Colors.indigo,
                              '/mood-mirror',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // EdgeX Tools Row 2 + Admin
                      Row(
                        children: [
                          Expanded(
                            child: _buildActionCard(
                              context,
                              'Resource Vault',
                              Icons.library_books_outlined,
                              Colors.green.shade600,
                              '/resource-vault',
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildActionCard(
                              context,
                              'Voice Coach',
                              Icons.mic_none_rounded,
                              Colors.redAccent,
                              '/voice-feedback',
                            ),
                          ),
                          if (user?.role == 'admin') ...[
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildActionCard(
                                context,
                                'Admin',
                                Icons.admin_panel_settings,
                                Colors.purpleAccent,
                                '/admin',
                              ),
                            ),
                          ] else ...[
                            const SizedBox(width: 16),
                            const Expanded(child: SizedBox()),
                          ],
                        ]
                      ),

                      const SizedBox(height: 24),
                      _buildPersonalizedGuidance(context, user?.grade),
                      const SizedBox(height: 24),
                      Text(
                        AppLocalizations.of(context)!.recommendedForYou,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 140,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            _buildRecommendationCard(context, 'Software Engineer', 'Tech', AppColors.primary),
                            _buildRecommendationCard(context, 'Data Scientist', 'Data', AppColors.secondary),
                            _buildRecommendationCard(context, 'Product Manager', 'Management', AppColors.neonCyan),
                          ],
                        ),
                      ),
                      const SizedBox(height: 80), // Bottom padding
                    ].animate(interval: 50.ms).fade(duration: 400.ms).slideY(begin: 0.05, curve: Curves.easeOutQuad),
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (err, stack) => Center(child: Text('Error: $err', style: TextStyle(color: theme.colorScheme.error))),
      ),
    );
  }

  Widget _buildMotivationCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.secondary,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lightbulb_outline, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                AppLocalizations.of(context)!.tipOfTheDay,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            '"The only way to do great work is to love what you do."',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '- Steve Jobs',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(BuildContext context, String title, IconData icon, Color color, String route) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      button: true,
      label: 'Navigate to $title',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push(route),
          borderRadius: BorderRadius.circular(24),
          splashColor: color.withOpacity(0.2),
          highlightColor: color.withOpacity(0.1),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B).withOpacity(0.6) : Colors.white.withOpacity(0.8),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(isDark ? 0.2 : 0.15),
                  blurRadius: 24,
                  spreadRadius: -4,
                  offset: const Offset(0, 10),
                ),
              ],
              border: Border.all(
                color: isDark ? color.withOpacity(0.3) : color.withOpacity(0.15),
                width: 1.5,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color.withOpacity(0.25), color.withOpacity(0.05)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(0.3),
                        blurRadius: 16,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Icon(icon, color: color, size: 30),
                ).animate()
                  .scale(duration: 500.ms, curve: Curves.easeOutBack, delay: 200.ms)
                  .shimmer(delay: 1.seconds, duration: 1.5.seconds, color: Colors.white24),
                const SizedBox(height: 16),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ).animate().fade(duration: 400.ms).slideY(begin: 0.15, curve: Curves.easeOutQuad),
    );
  }

  Widget _buildRecommendationCard(BuildContext context, String title, String category, Color color) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: () {
        // Navigate to Bot with query
        // We'll need to implement passing query to bot, for now just open bot
        // Ideally: context.push('/bot', extra: 'Tell me about $title career');
        // Since BotScreen might not handle extra yet, just push /bot
        context.push('/bot'); 
      },
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
             BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
          ],
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                category,
                style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            Row(
              children: [
                Text(
                  'Ask AI',
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 12, color: AppColors.primary),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.chat_bubble_outline, size: 14, color: AppColors.primary),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalizedGuidance(BuildContext context, String? grade) {
    final theme = Theme.of(context);
    final String normalizedGrade = (grade ?? '').toLowerCase();
    
    final l10n = AppLocalizations.of(context)!;
    String title = l10n.exploreFutureTitle;
    String subtitle = l10n.exploreFutureSubtitle;
    List<Map<String, dynamic>> steps = [
      {'icon': Icons.search, 'text': 'Browse through different Career Fields'},
      {'icon': Icons.chat_bubble_outline, 'text': 'Ask our AI bot for personalized advice'},
    ];

    if (normalizedGrade.contains('10')) {
      title = l10n.class10Title;
      subtitle = l10n.class10Subtitle;
      steps = [
        {'icon': Icons.biotech_outlined, 'text': 'Explore Science: Engineering and Medical paths'},
        {'icon': Icons.account_balance_outlined, 'text': 'Explore Commerce: Finance and Business paths'},
        {'icon': Icons.palette_outlined, 'text': 'Explore Arts: Design and Social Sciences'},
      ];
    } else if (normalizedGrade.contains('12')) {
      title = l10n.class12Title;
      subtitle = l10n.class12Subtitle;
      steps = [
        {'icon': Icons.assignment_outlined, 'text': 'Check Entrance Exam dates in Maharashtra'},
        {'icon': Icons.location_city_outlined, 'text': 'Filter Government Colleges for low fees'},
        {'icon': Icons.school_outlined, 'text': 'Compare Degree vs. Short-term Skill courses'},
      ];
    } else if (normalizedGrade.contains('grad') || normalizedGrade.contains('post')) {
      title = l10n.gradTitle;
      subtitle = l10n.gradSubtitle;
      steps = [
        {'icon': Icons.workspace_premium_outlined, 'text': 'Explore professional courses and certifications'},
        {'icon': Icons.trending_up, 'text': 'Review average salary trends for your field'},
        {'icon': Icons.business_center_outlined, 'text': 'Connect with AI for interview preparation tips'},
      ];
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: AppColors.primary),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(color: AppColors.textSecondaryLight, fontSize: 13),
          ),
          const SizedBox(height: 16),
          ...steps.map((step) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: Icon(step['icon'] as IconData, size: 16, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    step['text'] as String,
                    style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 14),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}
