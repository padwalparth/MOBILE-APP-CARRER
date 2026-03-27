import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/colors.dart';
import '../providers/directory_provider.dart';
import '../widgets/college_card.dart';
import '../widgets/course_card.dart';
import '../widgets/scholarship_card.dart';

class DirectoryScreen extends ConsumerWidget {
  const DirectoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text('Directory'),
          bottom: TabBar(
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondaryLight,
            tabs: const [
              Tab(text: 'Courses'),
              Tab(text: 'Colleges'),
              Tab(text: 'Scholarships'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Courses Tab
            Consumer(
              builder: (context, ref, child) {
                final coursesAsync = ref.watch(coursesProvider);
                return coursesAsync.when(
                  data: (courses) {
                    if (courses.isEmpty) {
                      return Center(child: Text('No courses found', style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color)));
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: courses.length,
                      itemBuilder: (context, index) => CourseCard(course: courses[index]),
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
                  error: (err, stack) => Center(child: Text('Error: $err', style: TextStyle(color: Theme.of(context).colorScheme.error))),
                );
              },
            ),
            // Colleges Tab
            Consumer(
              builder: (context, ref, child) {
                final collegesAsync = ref.watch(collegesProvider);
                return collegesAsync.when(
                  data: (colleges) {
                    if (colleges.isEmpty) {
                      return Center(child: Text('No colleges found', style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color)));
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: colleges.length,
                      itemBuilder: (context, index) {
                        return CollegeCard(
                          college: colleges[index],
                          onTap: () {
                            context.go('/main/directory/college-details', extra: colleges[index]);
                          },
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator(color: AppColors.secondary)),
                  error: (err, stack) => Center(child: Text('Error: $err', style: TextStyle(color: Theme.of(context).colorScheme.error))),
                );
              },
            ),
            // Scholarships Tab
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.school_outlined, size: 64, color: AppColors.primary),
                  const SizedBox(height: 16),
                  Text(
                    'Scholarships have moved!',
                    style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color, fontSize: 18),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.push('/scholarship-scout'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Open AI Scholarship Scout'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
