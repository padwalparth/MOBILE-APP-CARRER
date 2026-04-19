import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> signInWithEmail({
    required String email,
    required String password,
  });

  Future<Either<Failure, UserEntity>> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String role,
  });

  Future<Either<Failure, UserEntity>> signInWithGoogle();
  Future<Either<Failure, UserEntity>> signInWithApple();

  Future<Either<Failure, void>> sendPasswordResetEmail(String email);
  Future<Either<Failure, void>> sendEmailVerification();

  Future<Either<Failure, void>> signOut();
  Future<Either<Failure, void>> updateInterestField(String interest);
  Future<Either<Failure, void>> updateProfile({
    required String name,
    required String grade,
    required String schoolName,
    required String interestField,
    String? mbtiProfile,
    String? parentEmail,
    String? city,
  });

  Future<Either<Failure, UserEntity>> completeOnboarding({
    required String grade,
    required String schoolName,
    required String marks,
    required String interestField,
    required String curiosityField,
    String? mbtiProfile,
    String? parentEmail,
    String? city,
  });
  
  Stream<UserEntity?> get authStateChanges;
  
  Future<UserEntity?> getCurrentUser();
}
