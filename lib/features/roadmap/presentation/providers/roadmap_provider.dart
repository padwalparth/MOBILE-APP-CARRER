import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/milestone.dart';
import '../../domain/repositories/roadmap_repository.dart';
import '../../data/repositories/roadmap_repository_impl.dart';
import '../../data/sources/roadmap_data_source.dart';
import '../../../recommendation/presentation/providers/recommendation_provider.dart';

final roadmapRepositoryProvider = Provider<RoadmapRepository>((ref) {
  return RoadmapRepositoryImpl(RoadmapDataSource());
});

class RoadmapState {
  final bool isLoading;
  final List<Milestone> milestones;
  final String? careerPath;

  const RoadmapState({
    this.isLoading = false,
    this.milestones = const [],
    this.careerPath,
  });

  RoadmapState copyWith({
    bool? isLoading,
    List<Milestone>? milestones,
    String? careerPath,
  }) {
    return RoadmapState(
      isLoading: isLoading ?? this.isLoading,
      milestones: milestones ?? this.milestones,
      careerPath: careerPath ?? this.careerPath,
    );
  }
}

class RoadmapNotifier extends StateNotifier<RoadmapState> {
  final RoadmapRepository _repository;

  RoadmapNotifier(this._repository) : super(const RoadmapState());

  Future<void> loadRoadmap(String careerPath) async {
    state = state.copyWith(isLoading: true, careerPath: careerPath);
    final milestones = await _repository.getRoadmap(careerPath);
    state = state.copyWith(isLoading: false, milestones: milestones);
  }
}

final roadmapProvider = StateNotifierProvider<RoadmapNotifier, RoadmapState>((ref) {
  final repository = ref.watch(roadmapRepositoryProvider);
  final user = ref.watch(authStateChangesProvider).value;
  final notifier = RoadmapNotifier(repository);
  
  if (user != null && user.interestField != null && user.interestField!.isNotEmpty) {
    notifier.loadRoadmap(user.interestField!);
  } else {
    notifier.loadRoadmap('General');
  }
  
  return notifier;
});
