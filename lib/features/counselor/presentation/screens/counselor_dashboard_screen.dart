import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ai_career_guide/core/theme/colors.dart';
import 'package:ai_career_guide/features/admin/presentation/providers/admin_analytics_provider.dart';
import 'package:ai_career_guide/features/auth/presentation/providers/auth_provider.dart';
import 'package:ai_career_guide/features/auth/domain/entities/user_entity.dart';
import '../providers/counselor_provider.dart';
import '../../domain/entities/counselor_request.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

class CounselorDashboardScreen extends ConsumerWidget {
  const CounselorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsAsync = ref.watch(counselorRequestsStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('CONSULTANT HUB', style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.primary, fontSize: 13, letterSpacing: 2)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.white24, size: 20),
            onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: requestsAsync.when(
        data: (requests) {
          final user = ref.watch(authStateChangesProvider).value;
          final approvedRequests = requests.where((r) => r.status == 'approved').toList();
          
          return RefreshIndicator(
            onRefresh: () async => ref.refresh(counselorRequestsProvider),
            color: AppColors.primary,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // Counselor Profile Section
                SliverToBoxAdapter(child: _buildProfileCard(user)),
                
                // Upcoming Agenda (Expected Sessions)
                if (approvedRequests.isNotEmpty || requests.isEmpty)
                  SliverToBoxAdapter(child: _buildUpcomingAgenda(context, ref, approvedRequests)),

                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  sliver: SliverToBoxAdapter(child: _buildStatsHeader(requests)),
                ),

                const SliverPadding(
                  padding: EdgeInsets.fromLTRB(24, 24, 24, 8),
                  sliver: SliverToBoxAdapter(
                    child: Text('RECENT ACTIVITY', style: TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 2)),
                  ),
                ),

                if (requests.isEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                           final demoRequests = [
                             CounselorRequest(
                               id: 'demo1', userId: 'u1', userName: 'Aryan Sharma', userEmail: 'sharma.aryan@gmail.com', 
                               counselorId: 'c1', counselorName: 'You', timestamp: DateTime.now().subtract(const Duration(hours: 2)), 
                               status: 'pending', sessionId: 's1'
                             ),
                             CounselorRequest(
                               id: 'demo2', userId: 'u2', userName: 'Sarah Khan', userEmail: 'sarah.k@outlook.com', 
                               counselorId: 'c1', counselorName: 'You', timestamp: DateTime.now().subtract(const Duration(days: 1)), 
                               status: 'approved', sessionId: 's2', scheduledTime: 'May 20, 2026 at 4:30 PM'
                             ),
                             CounselorRequest(
                               id: 'demo3', userId: 'u3', userName: 'Rahul Verma', userEmail: 'rahul.v@college.edu', 
                               counselorId: 'c1', counselorName: 'You', timestamp: DateTime.now().subtract(const Duration(days: 3)), 
                               status: 'resolved', sessionId: 's3'
                             ),
                           ];
                           return _buildRequestCard(context, ref, demoRequests[index], isDemo: true);
                        },
                        childCount: 3,
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => _buildRequestCard(context, ref, requests[index]),
                        childCount: requests.length,
                      ),
                    ),
                  ),

                // ADMIN DATA SEEDER (Keep for utility)
                SliverToBoxAdapter(
                   child: Padding(
                     padding: const EdgeInsets.all(24.0),
                     child: Consumer(
                        builder: (context, ref, child) {
                          if (user?.role == 'admin' && requests.isEmpty) {
                             final adminState = ref.watch(adminAnalyticsProvider);
                             return Container(
                               padding: const EdgeInsets.all(24),
                               decoration: BoxDecoration(
                                 color: AppColors.primary.withOpacity(0.05),
                                 borderRadius: BorderRadius.circular(24),
                                 border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                               ),
                               child: Column(
                                 children: [
                                   const Icon(Icons.auto_fix_high_rounded, color: AppColors.primary, size: 40),
                                   const SizedBox(height: 16),
                                   const Text('Initialize Database', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                                   const SizedBox(height: 20),
                                   if (adminState.isLoading)
                                     const CircularProgressIndicator(color: AppColors.primary)
                                   else
                                     ElevatedButton(
                                       onPressed: () => ref.read(adminAnalyticsProvider.notifier).selfHeal(),
                                       style: ElevatedButton.styleFrom(
                                         backgroundColor: AppColors.primary,
                                         foregroundColor: Colors.black,
                                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                       ),
                                       child: const Text('FIX PERMISSIONS & DATA', style: TextStyle(fontWeight: FontWeight.w900)),
                                     ),
                                 ],
                               ),
                             );
                          }
                          return const SizedBox.shrink();
                        },
                     ),
                   ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(child: Text('Error loading requests: $e')),
      ),
    );
  }

  Widget _buildProfileCard(UserEntity? user) {
    if (user == null) return const SizedBox.shrink();

    final spec = user.specialization ?? 'Strategic Career Consultant';
    final exp = user.experience ?? 5;
    final rating = user.rating ?? 4.9;

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary.withOpacity(0.15), Colors.transparent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: AppColors.primary,
            child: Text(
              user.name.substring(0, 1).toUpperCase(),
              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 24),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.name.toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18, letterSpacing: 0.5)),
                Text(spec, style: const TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildProfileChip(Icons.stars_rounded, '$rating Rating'),
                    const SizedBox(width: 8),
                    _buildProfileChip(Icons.history_edu_rounded, '$exp+ Yrs Exp'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 14),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }

  Widget _buildUpcomingAgenda(BuildContext context, WidgetRef ref, List<CounselorRequest> agenda) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Text('UPCOMING AGENDA', style: TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 2)),
        ),
        SizedBox(
          height: 210,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: agenda.isEmpty ? 1 : agenda.length,
            itemBuilder: (context, index) {
              if (agenda.isEmpty) {
                return _buildEmptyAgendaCard();
              }
              final request = agenda[index];
              return _buildAgendaItem(context, ref, request);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyAgendaCard() {
    return Container(
      width: 280,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.calendar_today_rounded, color: Colors.white.withOpacity(0.1), size: 40),
          const SizedBox(height: 12),
          const Text('NO SESSIONS TODAY', style: TextStyle(color: Colors.white24, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1)),
        ],
      ),
    );
  }

  Widget _buildAgendaItem(BuildContext context, WidgetRef ref, CounselorRequest request) {
    return Container(
      width: 280,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppColors.surface, Color(0xFF1A1A1A)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.access_time_filled_rounded, color: AppColors.primary, size: 16),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(request.scheduledTime, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13, overflow: TextOverflow.ellipsis))),
            ],
          ),
          const Spacer(),
          Text(request.userName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 4),
          Text(request.userEmail, style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 11)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
               context.push('/counselor/session', extra: {
                'userId': request.userId,
                'sessionId': request.sessionId,
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.black,
              minimumSize: const Size(double.infinity, 40),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            child: const Text('OPEN CONSULTATION', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsHeader(List<CounselorRequest> requests) {
    final pending = requests.where((r) => r.status == 'pending').length;
    final scheduled = requests.where((r) => r.status == 'approved').length;
    final resolved = requests.where((r) => r.status == 'resolved').length;
    
    return Column(
      children: [
        Row(
          children: [
            _buildStatCard('PENDING', pending.toString(), AppColors.accent),
            const SizedBox(width: 12),
            _buildStatCard('CONFIRMED', scheduled.toString(), AppColors.primary),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildStatCard('GROWTH SCORE', '98%', AppColors.success),
            const SizedBox(width: 12),
            _buildStatCard('EST. EARNINGS', '₹${(resolved * 500) + (scheduled * 200)}', Colors.orangeAccent),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String val, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 9, letterSpacing: 1.5)),
            const SizedBox(height: 8),
            Text(val, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 24)),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestCard(BuildContext context, WidgetRef ref, CounselorRequest request, {bool isDemo = false}) {
    final timeStr = DateFormat('MMM d, h:mm a').format(request.timestamp);
    final status = request.status.toUpperCase();
    final isPending = request.status == 'pending';
    final isApproved = request.status == 'approved';

    Color statusColor = isPending ? AppColors.accent : (isApproved ? AppColors.primary : AppColors.success);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(backgroundColor: statusColor.withOpacity(0.1), radius: 20, child: Text(request.userName.substring(0, 1), style: TextStyle(color: statusColor, fontWeight: FontWeight.bold))),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(request.userName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
                  Text(request.userEmail, style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 11)),
                ]),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(status, style: TextStyle(color: statusColor, fontWeight: FontWeight.w900, fontSize: 8, letterSpacing: 1)),
                const SizedBox(height: 4),
                Text(timeStr, style: TextStyle(color: Colors.white.withOpacity(0.2), fontSize: 9)),
              ]),
            ],
          ),
          
          // Student Career Context Section
          if (request.userContext != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('STUDENT OVERVIEW', style: TextStyle(color: Colors.white24, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 1)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (request.userContext!['grade'] != null)
                        _buildSmallContextChip(Icons.school_rounded, 'Class ${request.userContext!['grade']}'),
                      if (request.userContext!['interestField'] != null)
                        _buildSmallContextChip(Icons.psychology_rounded, request.userContext!['interestField']),
                      if (request.userContext!['marks'] != null)
                        _buildSmallContextChip(Icons.assessment_rounded, '${request.userContext!['marks']}% Score'),
                      if (request.userContext!['city'] != null)
                        _buildSmallContextChip(Icons.location_on_rounded, request.userContext!['city']),
                    ],
                  ),
                ],
              ),
            ),
          ],
          if (isPending || isApproved) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                if (isPending) ...[
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _showScheduleDialog(context, ref, request),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), elevation: 0),
                      child: const Text('ACCEPT & SCHEDULE', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 10)),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                if (isApproved) ...[
                  Expanded(
                     child: ElevatedButton(
                      onPressed: () {
                        ref.read(counselorActionProvider.notifier).updateRequestStatus(request.id, 'resolved');
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Session with ${request.userName} marked as resolved.'),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.success.withOpacity(0.1), foregroundColor: AppColors.success, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), elevation: 0),
                      child: const Text('MARK RESOLVED', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 10)),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                IconButton(
                   onPressed: () {
                     context.push('/counselor/session', extra: {
                      'userId': request.userId,
                      'sessionId': request.sessionId,
                    });
                   },
                   icon: const Icon(Icons.history_rounded, size: 18),
                   style: IconButton.styleFrom(backgroundColor: Colors.white.withOpacity(0.05), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                ),
              ],
            ),
          ],
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.1, curve: Curves.easeOutQuart);
  }

  void _showScheduleDialog(BuildContext context, WidgetRef ref, CounselorRequest request) {
    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
    TimeOfDay selectedTime = const TimeOfDay(hour: 16, minute: 0);

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final formattedDate = DateFormat('MMM d, yyyy').format(selectedDate);
          final formattedTime = selectedTime.format(ctx);

          return AlertDialog(
            backgroundColor: AppColors.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: const Text('Schedule Session', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Student: ${request.userName}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                const SizedBox(height: 24),

                // Date Picker
                const Text('DATE', style: TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 90)),
                      builder: (context, child) => Theme(
                        data: ThemeData.dark().copyWith(
                          colorScheme: const ColorScheme.dark(primary: AppColors.primary, surface: AppColors.surface),
                        ),
                        child: child!,
                      ),
                    );
                    if (picked != null) setDialogState(() => selectedDate = picked);
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.glassBorder),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_month_rounded, color: AppColors.primary, size: 20),
                        const SizedBox(width: 12),
                        Text(formattedDate, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                        const Spacer(),
                        const Icon(Icons.arrow_drop_down, color: AppColors.textSecondary),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Time Picker
                const Text('TIME', style: TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: ctx,
                      initialTime: selectedTime,
                      builder: (context, child) => Theme(
                        data: ThemeData.dark().copyWith(
                          colorScheme: const ColorScheme.dark(primary: AppColors.primary, surface: AppColors.surface),
                        ),
                        child: child!,
                      ),
                    );
                    if (picked != null) setDialogState(() => selectedTime = picked);
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.glassBorder),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.access_time_rounded, color: AppColors.primary, size: 20),
                        const SizedBox(width: 12),
                        Text(formattedTime, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                        const Spacer(),
                        const Icon(Icons.arrow_drop_down, color: AppColors.textSecondary),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
              ),
              ElevatedButton(
                onPressed: () {
                  final slot = '$formattedDate at $formattedTime';
                  ref.read(counselorActionProvider.notifier).scheduleSession(request.id, slot);
                  Navigator.pop(dialogContext);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Session scheduled: $slot'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('CONFIRM', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSmallContextChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.primary, size: 10),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 9, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _confirmDecline(BuildContext context, WidgetRef ref, CounselorRequest request) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Decline Request?', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
        content: Text('Are you sure you want to decline the request from ${request.userName}? This cannot be undone.', 
          style: const TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(counselorActionProvider.notifier).updateRequestStatus(request.id, 'declined');
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Request declined.'), backgroundColor: AppColors.error),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('DECLINE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }
}

