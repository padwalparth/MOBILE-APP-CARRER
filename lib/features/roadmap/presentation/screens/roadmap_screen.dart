import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/colors.dart';
import '../providers/roadmap_provider.dart';
import '../../../recommendation/presentation/providers/recommendation_provider.dart';

class RoadmapScreen extends ConsumerStatefulWidget {
  const RoadmapScreen({super.key});

  @override
  ConsumerState<RoadmapScreen> createState() => _RoadmapScreenState();
}

class _RoadmapScreenState extends ConsumerState<RoadmapScreen> {
  @override
  void _loadData() {
    // Roadmap now auto-loads based on user interest in the provider
  }

  @override
  Widget build(BuildContext context) {
    final roadmapState = ref.watch(roadmapProvider);
    final milestones = roadmapState.milestones;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Roadmap: ${roadmapState.careerPath ?? "Loading..."}'),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.neonCyan),
            onPressed: _loadData,
          )
        ],
      ),
      body: roadmapState.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.neonCyan))
          : milestones.isEmpty
              ? _buildEmptyState(context)
              : ListView.builder(
                  padding: const EdgeInsets.all(24),
                  itemCount: milestones.length,
                  itemBuilder: (context, index) {
                    final isLast = index == milestones.length - 1;
                    final item = milestones[index];
                    
                    Color color;
                    IconData icon;
                    
                    if (item.status == 'completed') {
                      color = AppColors.neonGreen;
                      icon = Icons.check_circle;
                    } else if (item.status == 'in-progress') {
                      color = AppColors.primary;
                      icon = Icons.play_circle_fill;
                    } else {
                      color = AppColors.textSecondary;
                      icon = Icons.lock;
                    }

                    return IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Timeline Line & Dot
                          Column(
                            children: [
                              Icon(icon, color: color, size: 24),
                              if (!isLast)
                                Expanded(
                                  child: Container(
                                    width: 2,
                                    color: color.withOpacity(0.3),
                                    margin: const EdgeInsets.symmetric(vertical: 4),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(width: 16),
                          
                          // Content Card
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 24.0),
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).cardTheme.color,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: item.status == 'in-progress' 
                                      ? AppColors.primary.withOpacity(0.5) 
                                      : Colors.grey.shade200,
                                  ),
                                  boxShadow: item.status == 'in-progress'
                                    ? [
                                        BoxShadow(
                                          color: AppColors.primary.withOpacity(0.1),
                                          blurRadius: 10,
                                          spreadRadius: 2,
                                        )
                                      ]
                                    : [],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: TextStyle(
                                        color: item.status == 'locked' ? AppColors.textSecondaryLight : Theme.of(context).textTheme.titleMedium?.color,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      item.description,
                                      style: const TextStyle(
                                        color: AppColors.textSecondaryLight,
                                        fontSize: 14,
                                      ),
                                    ),
                                    if (item.status == 'in-progress') ...[
                                      const SizedBox(height: 12),
                                      LinearProgressIndicator(
                                        value: item.progress,
                                        backgroundColor: Colors.grey.withOpacity(0.2),
                                        color: AppColors.neonCyan,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      const SizedBox(height: 4),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: Text('${(item.progress * 100).toInt()}%', style: const TextStyle(color: AppColors.neonCyan, fontSize: 12)),
                                      ),
                                    ],
                                    if (item.requiredSkills.isNotEmpty) ...[
                                      const SizedBox(height: 12),
                                      const Text(
                                        'Key Skills:',
                                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondaryLight),
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: item.requiredSkills.map((skill) => Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: AppColors.primary.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                                          ),
                                          child: Text(
                                            skill,
                                            style: const TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.bold),
                                          ),
                                        )).toList(),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.map, size: 64, color: AppColors.textSecondary),
          const SizedBox(height: 16),
          Text(
            'No Roadmap Yet',
            style: TextStyle(
              color: Theme.of(context).textTheme.titleLarge?.color,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Take the Career Quiz to generate a path.',
            style: TextStyle(color: AppColors.textSecondaryLight),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.go('/quiz/intro'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Take Quiz'),
          ),
        ],
      ),
    );
  }
}
