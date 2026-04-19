import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ai_career_guide/core/theme/colors.dart';
import 'package:ai_career_guide/core/config/api_config.dart';
import 'package:ai_career_guide/core/utils/data_seeder.dart';
import 'package:ai_career_guide/features/auth/presentation/providers/auth_provider.dart';
import 'package:ai_career_guide/features/auth/domain/entities/user_entity.dart';
import 'package:ai_career_guide/features/admin/presentation/providers/admin_analytics_provider.dart';
import 'package:ai_career_guide/features/admin/data/repositories/admin_repository.dart';
import 'package:intl/intl.dart';
import 'package:ai_career_guide/core/services/pdf_export_service.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    Future.microtask(() => ref.read(adminAnalyticsProvider.notifier).loadDashboardData());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(adminAnalyticsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'ADMIN COMMAND CENTER',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 2, color: Colors.white),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 20),
            onPressed: () => ref.read(adminAnalyticsProvider.notifier).loadDashboardData(),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.white, size: 20),
            onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
          ),
          const SizedBox(width: 8),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: Colors.white38,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1),
          tabs: const [
            Tab(text: 'OVERVIEW', icon: Icon(Icons.analytics_rounded, size: 18)),
            Tab(text: 'STUDENTS', icon: Icon(Icons.school_rounded, size: 18)),
            Tab(text: 'COUNSELORS', icon: Icon(Icons.support_agent_rounded, size: 18)),
            Tab(text: 'REVIEWS', icon: Icon(Icons.rate_review_rounded, size: 18)),
            Tab(text: 'TOOLS', icon: Icon(Icons.construction_rounded, size: 18)),
          ],
        ),
      ),
      body: Column(
        children: [
          if (state.error != null)
            MaterialBanner(
              padding: const EdgeInsets.all(16),
              content: Text('ERROR: ${state.error}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
              backgroundColor: Colors.redAccent.withOpacity(0.8),
              actions: [
                TextButton(
                  onPressed: () => ref.read(adminAnalyticsProvider.notifier).loadDashboardData(),
                  child: const Text('RETRY', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                ),
              ],
            ),
          Expanded(
            child: state.isLoading 
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _buildOverviewTab(state),
                      _buildStudentsTab(state),
                      _buildCounselorsTab(state),
                      _buildReviewsTab(state),
                      _buildToolsTab(state),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTab(AdminAnalyticsState state) {
    final stats = state.stats ?? {};
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        _buildStatGrid(state, stats),
        const SizedBox(height: 24),
        if ((state.users.isEmpty || state.error != null) && !state.isLoading)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: (state.error != null ? AppColors.error : AppColors.primary).withOpacity(0.05), 
              borderRadius: BorderRadius.circular(16), 
              border: Border.all(color: (state.error != null ? AppColors.error : AppColors.primary).withOpacity(0.2))
            ),
            child: Column(
              children: [
                Icon(state.error != null ? Icons.warning_amber_rounded : Icons.auto_fix_high_rounded, 
                    color: state.error != null ? AppColors.error : AppColors.primary, size: 32),
                const SizedBox(height: 12),
                Text(state.error != null ? 'Data Recovery Warning' : 'Permissions or Data Issue Detected', 
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(state.error != null 
                    ? 'Database Sync Issues:\n${state.error}'
                    : 'Click below to explicitly grant admin permissions and initialize sample data.', 
                    textAlign: TextAlign.center, 
                    style: const TextStyle(color: Colors.white38, fontSize: 11)),
                const SizedBox(height: 16),
                if (state.error != null && state.error!.contains('23503'))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text('NOTE: Some users cannot be seeded because they are protected by Supabase Auth.', 
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.orangeAccent.withOpacity(0.8), fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ElevatedButton(
                  onPressed: () => ref.read(adminAnalyticsProvider.notifier).selfHeal(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: state.error != null ? AppColors.error : AppColors.primary, 
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  child: Text(state.error != null ? 'RETRY RECOVERY' : 'FIX PERMISSIONS & DATA', 
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                ),
              ],
            ),
          ),
        const SizedBox(height: 32),
        const Text('ONBOARDING FUNNEL', style: TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 2)),
        const SizedBox(height: 16),
        _buildFunnelWidget(stats),
        const SizedBox(height: 32),
        const Text('POPULAR CAREER PATHS', style: TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 2)),
        const SizedBox(height: 16),
        _buildCareerRanks(stats),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildStatGrid(AdminAnalyticsState state, Map<String, dynamic> stats) {
    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.5,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildMiniStatCard('TOTAL USERS', '${stats['totalUsers'] ?? 0}', Icons.people_outline_rounded, AppColors.primary),
        _buildMiniStatCard('STUDENTS', '${stats['totalStudents'] ?? 0}', Icons.school_outlined, Colors.cyanAccent),
        _buildMiniStatCard('COUNSELORS', '${stats['totalCounselors'] ?? 0}', Icons.support_agent_outlined, Colors.purpleAccent),
        _buildMiniStatCard('REVIEWS', '${stats['totalReviews'] ?? 0}', Icons.rate_review_outlined, Colors.orangeAccent),
      ],
    );
  }

  Widget _buildMiniStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 18),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20)),
              Text(label, style: const TextStyle(color: Colors.white38, fontWeight: FontWeight.w800, fontSize: 8, letterSpacing: 0.5)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFunnelWidget(Map<String, dynamic> stats) {
    final rate = (stats['onboardingRate'] ?? 0.0) / 100;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.glassBorder)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Onboarding Completion', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w700, fontSize: 13)),
              Text('${(rate * 100).toStringAsFixed(1)}%', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900)),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: rate,
            backgroundColor: Colors.white.withOpacity(0.05),
            color: AppColors.primary,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 16),
          Text(
            'High retention detected in month-over-month comparisons.',
            style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 11, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Widget _buildCareerRanks(Map<String, dynamic> stats) {
    final topCareers = (stats['topCareers'] as List? ?? []);
    if (topCareers.isEmpty) {
      return const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('No recommendation data collected yet.', style: TextStyle(color: Colors.white24))));
    }
    return Column(
      children: topCareers.map((c) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Row(
          children: [
            Container(
              height: 32, width: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), shape: BoxShape.circle),
              child: Text('${topCareers.indexOf(c) + 1}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900, fontSize: 12)),
            ),
            const SizedBox(width: 16),
            Expanded(child: Text(c['name'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
            Text('${c['count']} users', style: const TextStyle(color: Colors.white38, fontSize: 11, fontWeight: FontWeight.w600)),
          ],
        ),
      )).toList(),
    );
  }

  Widget _buildStudentsTab(AdminAnalyticsState state) {
    if (state.students.isEmpty) {
       return const Center(child: Text('No students registered yet.', style: TextStyle(color: Colors.white24)));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(24),
      itemCount: state.students.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final user = state.students[index];
        final hasSession = state.sessions.any((s) => s['userId'] == user.id);
        
        return Container(
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.glassBorder)),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            leading: Stack(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.cyanAccent.withOpacity(0.1),
                  child: Text(user.name.isNotEmpty ? user.name[0] : '?', style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.w900)),
                ),
                if (hasSession)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.surface, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            title: Row(
              children: [
                Text(user.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                if (hasSession) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                    child: const Text('ACTIVE', style: TextStyle(color: AppColors.success, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                  ),
                ],
              ],
            ),
            subtitle: Text(user.email, style: const TextStyle(color: Colors.white38, fontSize: 11)),
            trailing: const Icon(Icons.chevron_right_rounded, color: Colors.white24),
            onTap: () => _showCounselorTools(context, user),
          ),
        );
      },
    );
  }

  Widget _buildCounselorsTab(AdminAnalyticsState state) {
     return Scaffold(
       backgroundColor: Colors.transparent,
       body: state.counselors.isEmpty 
         ? const Center(child: Text('No counselors registered yet.', style: TextStyle(color: Colors.white24)))
         : ListView.separated(
             padding: const EdgeInsets.all(24),
             itemCount: state.counselors.length,
             separatorBuilder: (_, __) => const SizedBox(height: 12),
             itemBuilder: (context, index) {
               final user = state.counselors[index];
               return Container(
                 decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.glassBorder)),
                 child: ListTile(
                   contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                   leading: CircleAvatar(
                     backgroundColor: Colors.purpleAccent.withOpacity(0.1),
                     child: Text(user.name.isNotEmpty ? user.name[0] : '?', style: const TextStyle(color: Colors.purpleAccent, fontWeight: FontWeight.w900)),
                   ),
                   title: Text(user.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                   subtitle: Text(user.specialization ?? 'Career Advisor', style: const TextStyle(color: Colors.white38, fontSize: 11)),
                   trailing: Row(
                     mainAxisSize: MainAxisSize.min,
                     children: [
                       const Icon(Icons.star_rounded, color: Colors.amber, size: 14),
                       const SizedBox(width: 4),
                       Text('${user.rating ?? 5.0}', style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w700)),
                     ],
                   ),
                 ),
               );
             },
           ),
       floatingActionButton: FloatingActionButton.extended(
         onPressed: () => _showAddCounselorDialog(context),
         backgroundColor: AppColors.primary,
         icon: const Icon(Icons.person_add_rounded, color: Colors.black),
         label: const Text('ADD COUNSELOR', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 11)),
       ),
     );
  }

  void _showAddCounselorDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => _AddCounselorDialog(),
    );
  }

  void _showCounselorTools(BuildContext context, UserEntity user) {
     showModalBottomSheet(
       context: context,
       isScrollControlled: true,
       backgroundColor: AppColors.background,
       shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
       builder: (context) => _CounselorNotesSheet(user: user),
     );
  }

  Widget _buildReviewsTab(AdminAnalyticsState state) {
    if (state.reviews.isEmpty) {
      return const Center(child: Text('No reviews collected yet.', style: TextStyle(color: Colors.white24)));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(24),
      itemCount: state.reviews.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final review = state.reviews[index];
        final isCollege = review.targetType == 'college';
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          review.targetName.toUpperCase(),
                          style: const TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Review by ${review.authorName}',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: (isCollege ? Colors.blueAccent : Colors.purpleAccent).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      isCollege ? 'COLLEGE' : 'COUNSELOR',
                      style: TextStyle(color: isCollege ? Colors.blueAccent : Colors.purpleAccent, fontSize: 9, fontWeight: FontWeight.w900),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: List.generate(5, (i) => Icon(
                  Icons.star_rounded,
                  size: 14,
                  color: i < review.rating ? Colors.amber : Colors.white10,
                )),
              ),
              const SizedBox(height: 12),
              Text(
                review.comment,
                style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 12),
              Text(
                DateFormat('MMM d, yyyy').format(review.timestamp),
                style: const TextStyle(color: Colors.white24, fontSize: 10),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildToolsTab(AdminAnalyticsState state) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        _buildActionHeader('DATABASE MANAGEMENT'),
        const SizedBox(height: 16),
        _buildAdminActionCard(context, 'Seed Environment', 'Restore 100+ entries', Icons.data_exploration_rounded, AppColors.success, '', isSeedAction: true),
        const SizedBox(height: 32),
        const Text('DATABASE DIAGNOSTICS', style: TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 2)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.03),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Column(
            children: [
              const Row(
                children: [
                  Icon(Icons.terminal_rounded, color: AppColors.primary, size: 20),
                  SizedBox(width: 12),
                  Text('Provision Test Account', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 8),
              const Text('Transform your currently logged-in account into a Student profile to test journey progress and roadmap features.', 
                style: TextStyle(color: Colors.white38, fontSize: 11)),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    await ref.read(adminAnalyticsProvider.notifier).provisionAccount('student');
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Account provisioned as Student successfully.'),
                        backgroundColor: AppColors.success,
                      ));
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('PROVISION ME AS STUDENT', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        _buildAdminActionCard(context, 'Bulk CSV Upload', 'Import colleges/exams via file', Icons.upload_file_rounded, AppColors.primary, '/admin/bulk-upload'),
        
        const SizedBox(height: 32),
        _buildActionHeader('SECURITY & ACCESS LOGS'),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: state.securityLogs.isEmpty
            ? const Padding(padding: EdgeInsets.all(32), child: Center(child: Text('No security logs found.', style: TextStyle(color: Colors.white24))))
            : Column(
                children: state.securityLogs.map((log) => _buildSecurityLogEntry(log)).toList(),
              ),
        ),

        const SizedBox(height: 32),
        _buildActionHeader('ADMINISTRATIVE ACTIONS'),
        const SizedBox(height: 16),
        _buildAdminActionCard(context, 'Edit Programs', 'Modify academic catalog', Icons.menu_book_rounded, Colors.orangeAccent, '/main/directory'),
        const SizedBox(height: 12),
        _buildAdminActionCard(context, 'Clear Temporary Data', 'Optimize system performance', Icons.delete_sweep_rounded, AppColors.error, ''),
      ],
    );
  }

  Widget _buildSecurityLogEntry(Map<String, dynamic> log) {
    final date = DateFormat('HH:mm:ss').format(log['timestamp']);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.05)))),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.security_rounded, color: Colors.white38, size: 14),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(log['action'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
                Text(log['details'], style: const TextStyle(color: Colors.white24, fontSize: 10)),
              ],
            ),
          ),
          Text(date, style: const TextStyle(color: Colors.white10, fontSize: 10, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _buildActionHeader(String title) {
    return Text(title, style: const TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 2));
  }

  Widget _buildAdminActionCard(BuildContext context, String title, String subtitle, IconData icon, Color color, String route, {bool isSeedAction = false}) {
     return Container(
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.glassBorder)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
        subtitle: Text(subtitle, style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 11)),
        onTap: () async {
          if (isSeedAction) {
             await ref.read(adminAnalyticsProvider.notifier).selfHeal();
             final state = ref.read(adminAnalyticsProvider);
             if (state.error != null) {
               ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                 content: Text('Warning: ${state.error}'),
                 backgroundColor: AppColors.error,
               ));
             } else {
               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                 content: Text('Database resynced successfully.'),
                 backgroundColor: AppColors.success,
               ));
             }
          } else if (route.isNotEmpty) {
             context.push(route);
          }
        },
      ),
    );
  }

}

class _CounselorNotesSheet extends ConsumerStatefulWidget {
  final UserEntity user;
  const _CounselorNotesSheet({required this.user, super.key});

  @override
  ConsumerState<_CounselorNotesSheet> createState() => _CounselorNotesSheetState();
}

class _CounselorNotesSheetState extends ConsumerState<_CounselorNotesSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = widget.user;
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Text('STUDENT PROFILE', style: TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 2)),
              const Spacer(),
              IconButton(icon: const Icon(Icons.close, color: Colors.white24, size: 20), onPressed: () => Navigator.pop(context)),
            ],
          ),
          const SizedBox(height: 16),
          Text(currentUser.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 24)),
          Text(currentUser.email, style: const TextStyle(color: Colors.white38, fontSize: 13)),
          const SizedBox(height: 32),
          const Text('PRIVATE COUNSELOR NOTES', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w800, fontSize: 12)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.glassBorder)),
            child: TextField(
              controller: _controller,
              maxLines: 5,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: const InputDecoration(
                hintText: 'Add private observations or follow-up tasks...',
                hintStyle: TextStyle(color: Colors.white24, fontSize: 13),
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                   onPressed: () async {
                     final statsRepo = ref.read(adminRepositoryProvider);
                     final results = await statsRepo.getUserQuizResults(currentUser.id);
                     await PdfExportService.generateStudentJourneyReport(
                       userName: currentUser.name,
                       email: currentUser.email,
                       grade: currentUser.grade,
                       interestField: currentUser.interestField,
                       quizResults: results,
                     );
                   },
                   style: ElevatedButton.styleFrom(
                     backgroundColor: Colors.white.withOpacity(0.05),
                     foregroundColor: Colors.white,
                     padding: const EdgeInsets.symmetric(vertical: 16),
                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                   ),
                   child: const Row(
                     mainAxisAlignment: MainAxisAlignment.center,
                     children: [
                       Icon(Icons.picture_as_pdf_rounded, size: 18),
                       SizedBox(width: 8),
                       const Text('EXPORT JOURNEY', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11)),
                     ],
                   ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                   onPressed: () async {
                     if (_controller.text.isEmpty) return;
                     await ref.read(adminAnalyticsProvider.notifier).addCounselorNote(currentUser.id, _controller.text);
                     if (context.mounted) Navigator.pop(context);
                     if (context.mounted) {
                       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Counselor note updated.')));
                     }
                   },
                   style: ElevatedButton.styleFrom(
                     backgroundColor: AppColors.primary,
                     foregroundColor: Colors.black,
                     padding: const EdgeInsets.symmetric(vertical: 16),
                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                   ),
                   child: const Text('SAVE NOTES', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddCounselorDialog extends ConsumerStatefulWidget {
  @override
  ConsumerState<_AddCounselorDialog> createState() => _AddCounselorDialogState();
}

class _AddCounselorDialogState extends ConsumerState<_AddCounselorDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _specController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _specController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(adminAnalyticsProvider).isLoading;

    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text('ADD NEW COUNSELOR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildField(_nameController, 'Full Name', Icons.person_rounded),
              const SizedBox(height: 16),
              _buildField(_emailController, 'Email Address', Icons.email_rounded),
              const SizedBox(height: 16),
              _buildField(_passwordController, 'Initial Password', Icons.lock_rounded, isPassword: true),
              const SizedBox(height: 16),
              _buildField(_specController, 'Specialization', Icons.workspace_premium_rounded),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: isLoading ? null : () => Navigator.pop(context),
          child: const Text('CANCEL', style: TextStyle(color: Colors.white54, fontWeight: FontWeight.w700)),
        ),
        ElevatedButton(
          onPressed: isLoading ? null : () async {
            if (_formKey.currentState!.validate()) {
              final success = await ref.read(adminAnalyticsProvider.notifier).addCounselor(
                name: _nameController.text.trim(),
                email: _emailController.text.trim(),
                password: _passwordController.text.trim(),
                specialization: _specController.text.trim(),
              );
              
              if (success && mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Counselor account created successfully!'), backgroundColor: AppColors.success),
                );
              }
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: isLoading 
            ? const SizedBox(height: 14, width: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
            : const Text('CREATE', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 12)),
        ),
      ],
    );
  }

  Widget _buildField(TextEditingController controller, String label, IconData icon, {bool isPassword = false}) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white38, fontSize: 12),
        prefixIcon: Icon(icon, color: AppColors.primary, size: 18),
        filled: true,
        fillColor: Colors.black.withOpacity(0.3),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.glassBorder)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary)),
      ),
      validator: (v) => v!.isEmpty ? 'Required' : null,
    );
  }
}

