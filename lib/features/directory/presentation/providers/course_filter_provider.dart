import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/course_entity.dart';
import '../../domain/entities/college_entity.dart';
import 'directory_provider.dart';
import 'package:ai_career_guide/features/auth/presentation/providers/auth_provider.dart';

class CourseFilterState {
  final String selectedStream; // 'All', 'Science', 'Commerce', 'Arts'
  final String selectedCareerTrack; // 'All', 'Engineering', 'Medical', etc.
  final String searchQuery;
  final int maxSalary; // Default to e.g., 50 (LPA)

  const CourseFilterState({
    this.selectedStream = 'All',
    this.selectedCareerTrack = 'All',
    this.searchQuery = '',
    this.maxSalary = 60,
  });

  CourseFilterState copyWith({
    String? selectedStream,
    String? selectedCareerTrack,
    String? searchQuery,
    int? maxSalary,
  }) {
    return CourseFilterState(
      selectedStream: selectedStream ?? this.selectedStream,
      selectedCareerTrack: selectedCareerTrack ?? this.selectedCareerTrack,
      searchQuery: searchQuery ?? this.searchQuery,
      maxSalary: maxSalary ?? this.maxSalary,
    );
  }
}

class CourseFilterNotifier extends StateNotifier<CourseFilterState> {
  CourseFilterNotifier() : super(const CourseFilterState());

  void setStream(String stream) => state = state.copyWith(selectedStream: stream);
  
  void setCareerTrack(String track) {
    state = state.copyWith(selectedCareerTrack: track);
  }

  void setSearchQuery(String query) => state = state.copyWith(searchQuery: query);
  void setMaxSalary(int salary) => state = state.copyWith(maxSalary: salary);
  void reset() => state = const CourseFilterState();
}

final courseFilterProvider = StateNotifierProvider<CourseFilterNotifier, CourseFilterState>((ref) {
  final userAsync = ref.watch(authStateChangesProvider);
  final notifier = CourseFilterNotifier();
  
  userAsync.whenData((user) {
    if (user != null && user.interestField != null && user.interestField!.isNotEmpty) {
      final field = user.interestField!;
      
      // Known Streams
      final streams = ['Science', 'Commerce', 'Arts'];
      // Known Tracks
      final tracks = ['Engineering', 'Medical', 'Management', 'Accounting', 'Design', 'Legal', 'Social Care', 'Environmental', 'Content'];
      
      if (streams.contains(field)) {
        notifier.setStream(field);
      } else if (tracks.contains(field)) {
        notifier.setCareerTrack(field);
      }
    }
  });

  return notifier;
});

final filteredCoursesProvider = Provider<AsyncValue<List<CourseEntity>>>((ref) {
  final coursesAsync = ref.watch(coursesProvider);
  final filter = ref.watch(courseFilterProvider);

  return coursesAsync.whenData((courses) {
    return courses.where((course) {
      final query = filter.searchQuery.toLowerCase();
      final matchesSearch = query.isEmpty || 
                            course.name.toLowerCase().contains(query) || 
                            course.description.toLowerCase().contains(query) ||
                            course.requiredDocuments.any((d) => d.toLowerCase().contains(query));

      final matchesStream = filter.selectedStream == 'All' || course.stream == filter.selectedStream;
      final matchesTrack = filter.selectedCareerTrack == 'All' || course.careerTrack == filter.selectedCareerTrack;
      final matchesSalary = course.averageSalaryValue <= filter.maxSalary;

      if (filter.selectedCareerTrack != 'All') {
        return matchesSearch && matchesTrack && matchesSalary;
      }

      return matchesSearch && matchesStream && matchesSalary;
    }).toList();
  });
});

final filteredCollegesProvider = Provider<AsyncValue<List<CollegeEntity>>>((ref) {
  final collegesAsync = ref.watch(collegesProvider);
  final filter = ref.watch(courseFilterProvider);

  return collegesAsync.whenData((colleges) {
    return colleges.where((college) {
      final query = filter.searchQuery.toLowerCase();
      final matchesSearch = query.isEmpty || 
                            college.name.toLowerCase().contains(query) || 
                            college.location.toLowerCase().contains(query);

      final matchesStream = filter.selectedStream == 'All' || 
                            college.streams.contains(filter.selectedStream);

      final matchesTrack = filter.selectedCareerTrack == 'All' || 
                           college.categories.contains(filter.selectedCareerTrack);
      
      return matchesSearch && matchesStream && matchesTrack;
    }).toList();
  });
});
