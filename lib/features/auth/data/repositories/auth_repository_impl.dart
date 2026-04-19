import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:fpdart/fpdart.dart';
import 'package:ai_career_guide/core/services/supabase_service.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/user_model.dart';

import 'dart:async';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuth _firebaseAuth;
  final sb.SupabaseClient _supabase = SupabaseService.client;
  final _manualUserStream = StreamController<UserEntity?>.broadcast();

  AuthRepositoryImpl(this._firebaseAuth);

  @override
  Stream<UserEntity?> get authStateChanges {
    final controller = StreamController<UserEntity?>.broadcast();
    
    // 0. Emit current state immediately to reduce initial lag
    Future.microtask(() async {
      final initialUser = await getCurrentUser();
      if (!controller.isClosed) controller.add(initialUser);
    });

    // 1. Firebase Stream
    final firebaseStream = _firebaseAuth.authStateChanges().asyncMap((fbUser) async {
      if (fbUser == null) return null;
      return _fetchProfileFromSupabase(fbUser.uid, fbUser.email ?? '');
    });

    // 2. Supabase Stream
    final supabaseStream = _supabase.auth.onAuthStateChange.asyncMap((data) async {
      final sbUser = data.session?.user;
      if (sbUser == null) return null;
      return _fetchProfileFromSupabase(sbUser.id, sbUser.email ?? '');
    });

    // Merge everything
    final sub1 = firebaseStream.listen(controller.add);
    final sub2 = supabaseStream.listen(controller.add);
    final sub3 = _manualUserStream.stream.listen(controller.add);
    
    controller.onCancel = () {
      sub1.cancel();
      sub2.cancel();
      sub3.cancel();
    };
    
    return controller.stream;
  }

  Future<UserEntity?> _fetchProfileFromSupabase(String id, String email) async {
    try {
      final res = await _supabase.from('users').select().eq('id', id).maybeSingle();
      if (res != null) {
        return UserModel.fromSupabase(res);
      }

      // AUTO-PROVISION: If profile missing but email is known admin/counselor
      final lowerEmail = email.toLowerCase();
      String? autoRole;
      if (lowerEmail == 'counselor@careerguide.com') autoRole = 'counselor';
      if (lowerEmail == 'admin@careerguide.com' || lowerEmail == 'padwalparth7@gmail.com') autoRole = 'admin';
      // Add a generic check for "admin" in email for testing convenience
      if (lowerEmail.contains('admin@')) autoRole = 'admin';

      if (autoRole != null) {
        print('DEBUG: Auto-provisioning $autoRole profile for $email');
        final newUser = UserModel(
          id: id,
          email: email,
          name: autoRole == 'admin' ? 'Master Admin' : 'Lead Counselor',
          role: autoRole,
          hasCompletedOnboarding: true,
        );
        await _supabase.from('users').upsert(newUser.toSupabase());
        return newUser;
      }

      return null;
    } catch (e) {
      print('DEBUG: Profile fetch error for $id: $e');
      return null;
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    // Magic Counselor Login removal to ensure ID consistency with Supabase

    try {
      // 1. Try Supabase First (New Users)
      print('DEBUG: Attempting Supabase Sign In...');
      final sbRes = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      
      if (sbRes.user != null) {
        final profile = await _fetchProfileFromSupabase(sbRes.user!.id, email);
        return right(profile ?? UserModel(id: sbRes.user!.id, email: email, name: 'User', role: 'student'));
      }
    } catch (e) {
      print('DEBUG: Supabase Sign In failed, attempting Firebase fallback...');
      // 2. Fallback to Firebase (Legacy Users)
      try {
        final fbRes = await _firebaseAuth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        if (fbRes.user != null) {
          final profile = await _fetchProfileFromSupabase(fbRes.user!.uid, email);
          if (profile != null) return right(profile);
          
          // If profile missing in Supabase but found in Firebase Auth, we MUST wait or provision.
          return left(const Failure('Profile syncing... please try again in a moment.'));
        }
      } on FirebaseAuthException catch (fe) {
        return left(Failure(fe.message ?? 'Login failed'));
      }
    }
    return left(const Failure('Invalid email or password.'));
  }

  @override
  Future<Either<Failure, UserEntity>> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String role,
  }) async {
    try {
      // Always use Supabase for NEW signups
      final res = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {'name': name},
      );

      if (res.user == null) return left(const Failure('Sign up failed.'));

      final newUser = UserModel(
        id: res.user!.id,
        email: email,
        name: name,
        role: role,
        hasCompletedOnboarding: role != 'student',
      );

      // Create profile in Supabase users table
      await _supabase.from('users').upsert(newUser.toSupabase());

      return right(newUser);
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithGoogle() async {
    try {
      await _supabase.auth.signInWithOAuth(sb.OAuthProvider.google);
      return left(const Failure('Redirecting to Google...')); 
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithApple() async {
    try {
      await _supabase.auth.signInWithOAuth(sb.OAuthProvider.apple);
      return left(const Failure('Redirecting to Apple...'));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> sendPasswordResetEmail(String email) async {
    try {
      await _supabase.auth.resetPasswordForEmail(email);
      await _firebaseAuth.sendPasswordResetEmail(email: email);
      return right(null);
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> sendEmailVerification() async {
    return right(null);
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      _manualUserStream.add(null);
      await _firebaseAuth.signOut();
      await _supabase.auth.signOut();
      await GoogleSignIn().signOut();
      return right(null);
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    final sbUser = _supabase.auth.currentUser;
    if (sbUser != null) {
      return _fetchProfileFromSupabase(sbUser.id, sbUser.email ?? '');
    }
    
    final fbUser = _firebaseAuth.currentUser;
    if (fbUser != null) {
      return _fetchProfileFromSupabase(fbUser.uid, fbUser.email ?? '');
    }
    return null;
  }

  @override
  Future<Either<Failure, void>> updateInterestField(String interest) async {
    try {
      final user = await getCurrentUser();
      if (user != null) {
        await _supabase.from('users').update({'interest_field': interest}).eq('id', user.id);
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
    String? mbtiProfile,
    String? parentEmail,
    String? city,
  }) async {
    try {
      final user = await getCurrentUser();
      if (user != null) {
        await _supabase.from('users').update({
          'name': name,
          'grade': grade,
          'school_name': schoolName,
          'interest_field': interestField,
          if (mbtiProfile != null) 'mbti_profile': mbtiProfile,
          if (parentEmail != null) 'parent_email': parentEmail,
          if (city != null) 'city': city,
          'has_completed_onboarding': true,
        }).eq('id', user.id);
        return right(null);
      }
      return left(const Failure('User not logged in'));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> completeOnboarding({
    required String grade,
    required String schoolName,
    required String marks,
    required String interestField,
    required String curiosityField,
    String? mbtiProfile,
    String? parentEmail,
    String? city,
  }) async {
    try {
      final id = _supabase.auth.currentUser?.id ?? _firebaseAuth.currentUser?.uid;
      if (id == null) return left(const Failure('User not found'));

      await _supabase.from('users').update({
        'has_completed_onboarding': true,
        'grade': grade,
        'school_name': schoolName,
        'marks': marks,
        'interest_field': interestField,
        'curiosity_field': curiosityField,
        'mbti_profile': mbtiProfile,
        'parent_email': parentEmail,
        'city': city,
      }).eq('id', id);

      final profile = await _fetchProfileFromSupabase(id, _supabase.auth.currentUser?.email ?? _firebaseAuth.currentUser?.email ?? '');
      if (profile != null) {
        _manualUserStream.add(profile);
        return right(profile);
      }
      return left(const Failure('Failed to fetch updated profile'));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }
}
