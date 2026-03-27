import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  AuthRepositoryImpl(this._firebaseAuth, this._firestore);

  @override
  Stream<UserEntity?> get authStateChanges {
    return _firebaseAuth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) return null;
      try {
        final doc = await _firestore.collection('users').doc(firebaseUser.uid).get();
        if (doc.exists) {
          return UserModel.fromFirestore(doc);
        }
        // Fallback if user exists in Auth but not Firestore (edge case)
        return UserModel(
          id: firebaseUser.uid,
          email: firebaseUser.email ?? '',
          name: firebaseUser.displayName ?? 'Unknown',
          role: 'student',
          hasCompletedOnboarding: false,
        );
      } catch (e) {
        return null;
      }
    });
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      final doc = await _firestore.collection('users').doc(userCredential.user!.uid).get();
      
      if (!doc.exists) {
         return left(const Failure('User record not found in database.'));
      }
      return right(UserModel.fromFirestore(doc));
    } on FirebaseAuthException catch (e) {
      return left(Failure(e.message ?? 'An unknown error occurred'));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String role,
  }) async {
    try {
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final newUser = UserModel(
        id: userCredential.user!.uid,
        email: email,
        name: name,
        role: role,
        hasCompletedOnboarding: false,
      );

      await _firestore
          .collection('users')
          .doc(newUser.id)
          .set(newUser.toDocument());

      // Sign out immediately to prevent auto-login
      await _firebaseAuth.signOut();

      return right(newUser);
    } on FirebaseAuthException catch (e) {
      return left(Failure(e.message ?? 'Sign up failed'));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      await _firebaseAuth.signOut();
      return right(null);
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    final user = _firebaseAuth.currentUser;
    if (user != null) {
       final doc = await _firestore.collection('users').doc(user.uid).get();
       if (doc.exists) {
         return UserModel.fromFirestore(doc);
       }
    }
    return null;
  }
  @override
  Future<Either<Failure, void>> updateInterestField(String interest) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user != null) {
        await _firestore.collection('users').doc(user.uid).update({
          'interestField': interest,
        });
        return right(null);
      }
      return left(const Failure('User not logged in'));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }
  @override
  Future<Either<Failure, void>> updateProfile({
    required String name,
    required String grade,
    required String schoolName,
    required String interestField,
  }) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user != null) {
        await _firestore.collection('users').doc(user.uid).update({
          'name': name,
          'grade': grade,
          'schoolName': schoolName,
          'interestField': interestField,
        });
        return right(null);
      }
      return left(const Failure('User not logged in'));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }
}
