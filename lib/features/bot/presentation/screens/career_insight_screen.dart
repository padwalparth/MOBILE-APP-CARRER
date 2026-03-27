import 'package:flutter/material.dart';
import '../../../../core/theme/colors.dart';
import '../../domain/entities/chat_message.dart';

class CareerInsightScreen extends StatelessWidget {
  final CareerTrack track;

  const CareerInsightScreen({super.key, required this.track});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(context),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context),
                  const SizedBox(height: 30),
                  _buildSalarySection(context),
                  const SizedBox(height: 30),
                  _buildInstitutionsSection(context),
                  const SizedBox(height: 30),
                  _buildCoursesSection(context),
                  const SizedBox(height: 30),
                  _buildAlumniSection(context),
                  const SizedBox(height: 30),
                  _buildAlternateYouSection(context),
                  const SizedBox(height: 50), // Bottom padding
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 120.0,
      floating: false,
      pinned: true,
      elevation: 0,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded),
        onPressed: () => Navigator.pop(context),
      ),
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: true,
        title: Text(
          track.name,
          style: TextStyle(
            color: Theme.of(context).textTheme.titleLarge?.color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Text(
              track.emoji,
              style: const TextStyle(fontSize: 48),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            track.description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Theme.of(context).textTheme.bodyLarge?.color?.withValues(alpha: 0.8),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSalarySection(BuildContext context) {
    return _SectionWrapper(
      title: 'Potential Earnings 💰',
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.neonGreen.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.neonGreen.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            const Icon(Icons.payments_outlined, color: AppColors.neonGreen),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Avg. Salary in India',
                  style: TextStyle(fontSize: 12, color: AppColors.neonGreen, fontWeight: FontWeight.bold),
                ),
                Text(
                  track.salaryRange,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInstitutionsSection(BuildContext context) {
    return _SectionWrapper(
      title: 'Top Government Institutions 🏛',
      child: Column(
        children: track.topInstitutions.map((inst) {
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            elevation: 0,
            color: Theme.of(context).cardColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Theme.of(context).dividerColor.withValues(alpha: 0.1)),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              title: Text(inst.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${inst.city} • Admission: ${inst.admissionCriteria}',
                      style: const TextStyle(fontSize: 12)),
                ],
              ),
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.account_balance_outlined, color: AppColors.primary, size: 20),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCoursesSection(BuildContext context) {
    return _SectionWrapper(
      title: 'Free Learning Path 📚',
      child: Column(
        children: track.freeCourses.map((course) {
          return ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.play_circle_fill, color: AppColors.neonCyan),
            title: Text(course.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            subtitle: Text(course.platform, style: const TextStyle(fontSize: 12)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 14),
            onTap: () {
              // TODO: Launch URL
            },
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAlumniSection(BuildContext context) {
    return _SectionWrapper(
      title: 'Success Story 👤',
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.secondary.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.secondary.withValues(alpha: 0.15)),
        ),
        child: Text(
          track.alumniStory,
          style: const TextStyle(fontStyle: FontStyle.italic, height: 1.6),
        ),
      ),
    );
  }

  Widget _buildAlternateYouSection(BuildContext context) {
    return _SectionWrapper(
      title: 'Alternate You — Day at 28 🔮',
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.neonPurple.withValues(alpha: 0.1),
              AppColors.primary.withValues(alpha: 0.1),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.neonPurple.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            const Icon(Icons.auto_awesome, color: AppColors.neonPurple),
            const SizedBox(height: 12),
            Text(
              track.alternateYouDay,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w500, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionWrapper extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionWrapper({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        child,
      ],
    );
  }
}
