import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/colors.dart';
import '../providers/directory_provider.dart';
import '../providers/course_filter_provider.dart';
import '../providers/comparison_provider.dart';
import '../widgets/college_card.dart';
import '../widgets/course_card.dart';
import 'package:flutter_animate/flutter_animate.dart';

class DirectoryScreen extends ConsumerWidget {
  const DirectoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final comparisonList = ref.watch(comparisonProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          centerTitle: true,
          title: const Text(
            'Explore Directory',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20, letterSpacing: -0.5, color: Colors.white),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            onPressed: () => context.pop(),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(60),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.glassBorder),
              ),
              child: TabBar(
                dividerColor: Colors.transparent,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: AppColors.primaryGradient,
                ),
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white54,
                labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, letterSpacing: 0.5),
                unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                tabs: const [
                  Tab(text: 'COURSES'),
                  Tab(text: 'COLLEGES'),
                ],
              ),
            ),
          ),
        ),
        body: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: TabBarView(
                    children: [
                      // Courses Tab
                      _buildCoursesTab(context, ref),
                      // Colleges Tab
                      _buildCollegesTab(context, ref),
                    ],
                  ),
                ),
                _buildScholarshipBanner(context),
              ],
            ),
            if (comparisonList.isNotEmpty)
              Positioned(
                bottom: 100,
                right: 20,
                left: 20,
                child: _buildComparisonFAB(context, comparisonList, ref),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCoursesTab(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        _buildFilterBar(ref),
        Expanded(
          child: _buildCourseList(context, ref),
        ),
      ],
    );
  }

  Widget _buildFilterBar(WidgetRef ref) {
    final filter = ref.watch(courseFilterProvider);
    final streams = ['All', 'Science', 'Commerce', 'Arts'];
    final careerTracks = ['All', 'Engineering', 'Medical', 'Management', 'Accounting', 'Design', 'Legal', 'Social Care', 'Environmental', 'Content'];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: TextField(
              onChanged: (val) => ref.read(courseFilterProvider.notifier).setSearchQuery(val),
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Search courses, colleges, or requirements...',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 13),
                prefixIcon: Icon(Icons.search_rounded, color: AppColors.primary.withOpacity(0.5), size: 20),
                filled: true,
                fillColor: AppColors.surface,
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(color: AppColors.glassBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(color: AppColors.glassBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
              ),
            ),
          ),
          
          // Trending Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(24, 0, 20, 16),
            child: Row(
              children: [
                const Text('TRENDING:', style: TextStyle(color: Colors.white24, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 1)),
                const SizedBox(width: 8),
                ...['IIT Bombay', 'MBBS', 'VJTI', 'Legal', 'Design'].map((term) => Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: InkWell(
                    onTap: () => ref.read(courseFilterProvider.notifier).setSearchQuery(term),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.primary.withOpacity(0.1)),
                      ),
                      child: Text(
                        term,
                        style: const TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                )),
              ],
            ),
          ),
          
          // Stream Filter
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('FILTERS', style: TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                GestureDetector(
                  onTap: () => ref.read(courseFilterProvider.notifier).reset(),
                  child: const Text('CLEAR ALL', style: TextStyle(color: AppColors.primary, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1)),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: streams.map((stream) {
                final isSelected = filter.selectedStream == stream;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(stream),
                    selected: isSelected,
                    onSelected: (_) => ref.read(courseFilterProvider.notifier).setStream(stream),
                    backgroundColor: AppColors.surface,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.black : Colors.white70,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    side: BorderSide(color: isSelected ? Colors.transparent : AppColors.glassBorder),
                    showCheckmark: false,
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          // Career Track Filter
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: careerTracks.map((track) {
                final isSelected = filter.selectedCareerTrack == track;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(track.toUpperCase()),
                    selected: isSelected,
                    onSelected: (_) => ref.read(courseFilterProvider.notifier).setCareerTrack(track),
                    backgroundColor: AppColors.surface,
                    selectedColor: AppColors.primary.withOpacity(0.8),
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.black : Colors.white38,
                      fontWeight: FontWeight.w900,
                      fontSize: 10,
                      letterSpacing: 0.5,
                    ),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    side: BorderSide(color: isSelected ? Colors.transparent : AppColors.glassBorder.withOpacity(0.5)),
                    showCheckmark: false,
                  ),
                );
              }).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Row(
              children: [
                const Text('MAX SALARY:', style: TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
                const SizedBox(width: 12),
                Expanded(
                  child: SliderTheme(
                    data: SliderThemeData(
                      activeTrackColor: AppColors.primary,
                      inactiveTrackColor: AppColors.surface,
                      thumbColor: AppColors.primary,
                      overlayColor: AppColors.primary.withOpacity(0.1),
                      trackHeight: 2,
                    ),
                    child: Slider(
                      value: filter.maxSalary.toDouble(),
                      min: 0,
                      max: 60,
                      divisions: 12,
                      label: '${filter.maxSalary} LPA',
                      onChanged: (val) => ref.read(courseFilterProvider.notifier).setMaxSalary(val.toInt()),
                    ),
                  ),
                ),
                Text('${filter.maxSalary} LPA', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCourseList(BuildContext context, WidgetRef ref) {
    final filteredCoursesAsync = ref.watch(filteredCoursesProvider);

    return filteredCoursesAsync.when(
      data: (courses) {
        if (courses.isEmpty) {
          return const Center(child: Text('No courses match your filters', style: TextStyle(color: Colors.white54)));
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          physics: const BouncingScrollPhysics(),
          itemCount: courses.length,
          itemBuilder: (context, index) => CourseCard(
            course: courses[index],
            onTap: () => context.push('/main/directory/course-details', extra: courses[index]),
          ).animate().fadeIn(delay: (index * 50).ms).slideY(begin: 0.1),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
      error: (err, _) => Center(child: Text('Error: $err', style: const TextStyle(color: AppColors.error))),
    );
  }

  Widget _buildComparisonFAB(BuildContext context, List<dynamic> list, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '${list.length} selected for comparison',
            style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w800, fontSize: 14),
          ),
          Row(
            children: [
              TextButton(
                onPressed: () => ref.read(comparisonProvider.notifier).clear(),
                child: const Text('CLEAR', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 12)),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: list.length < 2 
                  ? null 
                  : () => context.push('/main/directory/comparison', extra: list),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('COMPARE NOW', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    ).animate().slideY(begin: 1, curve: Curves.easeOutCubic);
  }

  Widget _buildCollegesTab(BuildContext context, WidgetRef ref) {
    final collegesAsync = ref.watch(filteredCollegesProvider);
    return collegesAsync.when(
      data: (colleges) {
        if (colleges.isEmpty) {
          return const Center(child: Text('No colleges match your filters', style: TextStyle(color: Colors.white54)));
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
          physics: const BouncingScrollPhysics(),
          itemCount: colleges.length,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CollegeCard(
                college: colleges[index],
                onTap: () => context.go('/main/directory/college-details', extra: colleges[index]),
              ),
            ).animate().fadeIn(delay: (index * 50).ms).slideY(begin: 0.1);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
      error: (err, _) => Center(child: Text('Error: $err', style: const TextStyle(color: AppColors.error))),
    );
  }

  Widget _buildScholarshipBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.accent.withOpacity(0.1), shape: BoxShape.circle),
            child: const Icon(Icons.stars_rounded, color: AppColors.accent, size: 28),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Scholarship Scout', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 4),
                Text('AI-powered funding matches', style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13)),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => context.push('/scholarship-scout'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('OPEN', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.2);
  }
}
