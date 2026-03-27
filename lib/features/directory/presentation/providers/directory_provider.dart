import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/college_entity.dart';
import '../../domain/entities/course_entity.dart';
import '../../domain/repositories/directory_repository.dart';
import '../../data/repositories/directory_repository_impl.dart';
import '../../domain/usecases/get_courses_usecase.dart';
import '../../domain/usecases/get_colleges_usecase.dart';
import '../../domain/usecases/get_scholarships_usecase.dart';
import '../../domain/entities/scholarship_entity.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

// Repository Provider
final directoryRepositoryProvider = Provider<DirectoryRepository>((ref) {
  return DirectoryRepositoryImpl(FirebaseFirestore.instance);
});

// Use Case Providers
final getCoursesUseCaseProvider = Provider((ref) {
  return GetCoursesUseCase(ref.watch(directoryRepositoryProvider));
});

final getCollegesUseCaseProvider = Provider((ref) {
  return GetCollegesUseCase(ref.watch(directoryRepositoryProvider));
});

final getScholarshipsUseCaseProvider = Provider((ref) {
  return GetScholarshipsUseCase(ref.watch(directoryRepositoryProvider));
});

// Future Providers for UI
final coursesProvider = FutureProvider<List<CourseEntity>>((ref) async {
  final user = await ref.watch(authStateChangesProvider.future);
  final category = user?.interestField;
  
  final useCase = ref.watch(getCoursesUseCaseProvider);
  final result = await useCase(category: category);
  return result.fold(
    (failure) => throw failure.message,
    (courses) => courses,
  );
});

final collegesProvider = FutureProvider<List<CollegeEntity>>((ref) async {
  final user = await ref.watch(authStateChangesProvider.future);
  final category = user?.interestField;

  final useCase = ref.watch(getCollegesUseCaseProvider);
  final result = await useCase(category: category);
  return result.fold(
    (failure) => throw failure.message,
    (colleges) => colleges,
  );
});

final scholarshipsProvider = FutureProvider<List<ScholarshipEntity>>((ref) async {
  final user = await ref.watch(authStateChangesProvider.future);
  final category = user?.interestField;

  final useCase = ref.watch(getScholarshipsUseCaseProvider);
  final result = await useCase(category: category);
  return result.fold(
    (failure) => throw failure.message,
    (scholarships) => scholarships,
  );
});
