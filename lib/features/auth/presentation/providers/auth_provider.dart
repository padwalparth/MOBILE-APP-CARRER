import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/models/user_model.dart';
import '../../domain/usecases/sign_in_usecase.dart';
import '../../domain/usecases/sign_up_usecase.dart';
import '../../domain/usecases/sign_out_usecase.dart';

// Dependency Injection
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(FirebaseAuth.instance);
});

final signInUseCaseProvider = Provider((ref) {
  return SignInUseCase(ref.watch(authRepositoryProvider));
});

final signUpUseCaseProvider = Provider((ref) {
  return SignUpUseCase(ref.watch(authRepositoryProvider));
});

final signOutUseCaseProvider = Provider((ref) {
  return SignOutUseCase(ref.watch(authRepositoryProvider));
});

final authStateChangesProvider = StreamProvider<UserEntity?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

// State
class AuthState {
  final bool isLoading;
  final UserEntity? user;
  final String? error;

  const AuthState({this.isLoading = false, this.user, this.error});

  AuthState copyWith({bool? isLoading, UserEntity? user, String? error}) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      error: error,
    );
  }
}

// Controller
class AuthController extends StateNotifier<AuthState> {
  final SignInUseCase _signInUseCase;
  final SignUpUseCase _signUpUseCase;
  final SignOutUseCase _signOutUseCase;
  final AuthRepository _repository;

  AuthController({
    required SignInUseCase signInUseCase,
    required SignUpUseCase signUpUseCase,
    required SignOutUseCase signOutUseCase,
    required AuthRepository repository,
  })  : _signInUseCase = signInUseCase,
        _signUpUseCase = signUpUseCase,
        _signOutUseCase = signOutUseCase,
        _repository = repository,
        super(const AuthState());

  Future<void> signIn(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _signInUseCase(email: email, password: password);
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure.message),
      (user) => state = state.copyWith(isLoading: false, user: user),
    );
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String name,
    required String role,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _signUpUseCase(
      email: email,
      password: password,
      name: name,
      role: role,
    );
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure.message),
      (user) => state = state.copyWith(isLoading: false, user: user),
    );
  }

  Future<void> signInWithGoogle() async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _repository.signInWithGoogle();
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure.message),
      (user) => state = state.copyWith(isLoading: false, user: user),
    );
  }

  Future<void> signInWithApple() async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _repository.signInWithApple();
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure.message),
      (user) => state = state.copyWith(isLoading: false, user: user),
    );
  }

  Future<void> sendPasswordResetEmail(String email) async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _repository.sendPasswordResetEmail(email);
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure.message),
      (_) => state = state.copyWith(isLoading: false),
    );
  }

  Future<void> sendEmailVerification() async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _repository.sendEmailVerification();
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure.message),
      (_) => state = state.copyWith(isLoading: false),
    );
  }

  Future<void> signOut() async {
    state = state.copyWith(isLoading: true);
    await _signOutUseCase();
    state = const AuthState();
  }

  Future<void> updateInterest(String interest) async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _repository.updateInterestField(interest);
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure.message),
      (_) {
        if (state.user != null) {
          final updatedUser = UserModel.fromEntity(state.user!).copyWith(interestField: interest);
          state = state.copyWith(isLoading: false, user: updatedUser);
        } else {
          state = state.copyWith(isLoading: false);
        }
      },
    );
  }

  Future<void> updateProfile({
    required String name,
    required String grade,
    required String schoolName,
    required String interestField,
    String? mbtiProfile,
    String? parentEmail,
    String? city,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _repository.updateProfile(
      name: name,
      grade: grade,
      schoolName: schoolName,
      interestField: interestField,
      mbtiProfile: mbtiProfile,
      parentEmail: parentEmail,
      city: city,
    );
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure.message),
      (_) {
        if (state.user != null) {
          final updatedUser = UserModel.fromEntity(state.user!).copyWith(
            name: name,
            grade: grade,
            schoolName: schoolName,
            interestField: interestField,
            mbtiProfile: mbtiProfile,
            parentEmail: parentEmail,
            city: city,
          );
          state = state.copyWith(isLoading: false, user: updatedUser);
        } else {
          state = state.copyWith(isLoading: false);
        }
      },
    );
  }

  Future<void> completeOnboarding({
    required String grade,
    required String schoolName,
    required String marks,
    required String interestField,
    required String curiosityField,
    String? mbtiProfile,
    String? parentEmail,
    String? city,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _repository.completeOnboarding(
      grade: grade,
      schoolName: schoolName,
      marks: marks,
      interestField: interestField,
      curiosityField: curiosityField,
      mbtiProfile: mbtiProfile,
      parentEmail: parentEmail,
      city: city,
    );
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure.message),
      (user) => state = state.copyWith(isLoading: false, user: user),
    );
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(
    signInUseCase: ref.watch(signInUseCaseProvider),
    signUpUseCase: ref.watch(signUpUseCaseProvider),
    signOutUseCase: ref.watch(signOutUseCaseProvider),
    repository: ref.watch(authRepositoryProvider),
  );
});
