import 'package:flutter/material.dart';
import '../../../../core/theme/colors.dart';
import '../../domain/entities/chat_message.dart';
import 'package:flutter_animate/flutter_animate.dart';

class CareerInsightScreen extends StatelessWidget {
  final CareerTrack track;

  const CareerInsightScreen({super.key, required this.track});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildSliverAppBar(context),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context),
                  const SizedBox(height: 48),
                  _buildSalarySection(context),
                  const SizedBox(height: 40),
                  _buildInstitutionsSection(context),
                  const SizedBox(height: 40),
                  _buildCoursesSection(context),
                  const SizedBox(height: 40),
                  _buildAlumniSection(context),
                  const SizedBox(height: 40),
                  _buildAlternateYouSection(context),
                  const SizedBox(height: 40),
                  _buildFAQSection(context),
                  const SizedBox(height: 100), // Bottom padding
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFAQSection(BuildContext context) {
    return _SectionWrapper(
      title: 'EXPERT AI Q&A',
      child: Column(
        children: track.faqs.asMap().entries.map((entry) {
          final faq = entry.value;
          final i = entry.key;
          return _FAQCard(faq: faq).animate().fadeIn(delay: (1200 + (i * 100)).ms).slideY(begin: 0.1);
        }).toList(),
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 0,
      floating: false,
      pinned: true,
      elevation: 0,
      backgroundColor: AppColors.background,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      centerTitle: true,
      title: Text(
        track.name,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 18,
          letterSpacing: -0.5,
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.glassBorder),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.1),
                  blurRadius: 30,
                  spreadRadius: 10,
                ),
              ],
            ),
            child: Text(
              track.emoji,
              style: const TextStyle(fontSize: 48),
            ),
          ),
        ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
        const SizedBox(height: 32),
        Text(
          track.description,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            color: Colors.white.withOpacity(0.7),
            height: 1.6,
            fontWeight: FontWeight.w500,
          ),
        ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
      ],
    );
  }

  Widget _buildSalarySection(BuildContext context) {
    return _SectionWrapper(
      title: 'MARKET VALUE',
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.success.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.payments_rounded, color: AppColors.success, size: 24),
            ),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'AVERAGE SALARY',
                  style: TextStyle(fontSize: 10, color: AppColors.success, fontWeight: FontWeight.w900, letterSpacing: 1),
                ),
                const SizedBox(height: 4),
                Text(
                  track.salaryRange,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -0.5),
                ),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 300.ms).slideX(begin: 0.1);
  }

  Widget _buildInstitutionsSection(BuildContext context) {
    return _SectionWrapper(
      title: 'TOP INSTITUTIONS',
      child: Column(
        children: track.topInstitutions.asMap().entries.map((entry) {
          final inst = entry.value;
          final i = entry.key;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.glassBorder),
            ),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(inst.name, style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 15)),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('${inst.city} • Admission: ${inst.admissionCriteria}',
                    style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.5))),
              ),
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.account_balance_rounded, color: AppColors.primary, size: 20),
              ),
            ),
          ).animate().fadeIn(delay: (400 + (i * 100)).ms).slideX(begin: 0.1);
        }).toList(),
      ),
    );
  }

  Widget _buildCoursesSection(BuildContext context) {
    return _SectionWrapper(
      title: 'LEARNING PATH',
      child: Column(
        children: track.freeCourses.asMap().entries.map((entry) {
          final course = entry.value;
          final i = entry.key;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.glassBorder),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              leading: const Icon(Icons.play_circle_fill_rounded, color: AppColors.accent, size: 24),
              title: Text(course.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
              subtitle: Text(course.platform, style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.5))),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.white24),
              onTap: () {},
            ),
          ).animate().fadeIn(delay: (600 + (i * 100)).ms).slideX(begin: 0.1);
        }).toList(),
      ),
    );
  }

  Widget _buildAlumniSection(BuildContext context) {
    return _SectionWrapper(
      title: 'SUCCESS STORY',
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Column(
          children: [
            const Icon(Icons.format_quote_rounded, color: AppColors.primary, size: 32),
            const SizedBox(height: 16),
            Text(
              track.alumniStory,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withOpacity(0.85), height: 1.7, fontStyle: FontStyle.italic, fontSize: 15),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.1);
  }

  Widget _buildAlternateYouSection(BuildContext context) {
    return _SectionWrapper(
      title: 'THE ALTERNATE YOU',
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primary.withOpacity(0.15),
              AppColors.accent.withOpacity(0.15),
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.primary.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            const Icon(Icons.auto_awesome_rounded, color: AppColors.accent, size: 28),
            const SizedBox(height: 16),
            Text(
              track.alternateYouDay,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600, height: 1.6, color: Colors.white, fontSize: 14),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 1000.ms).slideY(begin: 0.1);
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
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 16),
          child: Text(
            title,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.primary, letterSpacing: 2),
          ),
        ),
        child,
      ],
    );
  }
}

class _FAQCard extends StatefulWidget {
  final CareerFAQ faq;

  const _FAQCard({required this.faq});

  @override
  State<_FAQCard> createState() => _FAQCardState();
}

class _FAQCardState extends State<_FAQCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _isExpanded ? AppColors.primary.withOpacity(0.3) : AppColors.glassBorder),
      ),
      child: Column(
        children: [
          ListTile(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            leading: Icon(
              Icons.help_outline_rounded,
              color: _isExpanded ? AppColors.primary : Colors.white38,
              size: 20,
            ),
            title: Text(
              widget.faq.question,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: _isExpanded ? AppColors.primary : Colors.white,
              ),
            ),
            trailing: Icon(
              _isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
              color: Colors.white24,
            ),
          ),
          if (_isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Text(
                widget.faq.answer,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: Colors.white.withOpacity(0.7),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.05),
        ],
      ),
    );
  }
}
