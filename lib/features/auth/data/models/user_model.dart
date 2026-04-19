import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.email,
    required super.name,
    required super.role,
    super.photoUrl,
    super.hasCompletedOnboarding = false,
    super.grade,
    super.schoolName,
    super.interestField,
    super.curiosityField,
    super.marks,
    super.mbtiProfile,
    super.parentEmail,
    super.city,
    super.specialization,
    super.rating,
    super.reviewCount,
    super.experience,
  });

  // ── From Firestore (legacy, kept for auth_repository_impl) ──────────────
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      role: data['role'] ?? 'student',
      photoUrl: data['photoUrl'],
      hasCompletedOnboarding: data['hasCompletedOnboarding'] ?? false,
      grade: data['grade'],
      schoolName: data['schoolName'],
      interestField: data['interestField'],
      curiosityField: data['curiosityField'],
      marks: data['marks'],
      mbtiProfile: data['mbtiProfile'],
      parentEmail: data['parentEmail'],
      city: data['city'],
      specialization: data['specialization'],
      rating: data['rating']?.toDouble(),
      reviewCount: data['reviewCount'],
      experience: data['experience'],
    );
  }

  // ── From Supabase row ────────────────────────────────────────────────────
  factory UserModel.fromSupabase(Map<String, dynamic> row) {
    return UserModel(
      id: row['id']?.toString() ?? '',
      email: row['email'] ?? '',
      name: row['name'] ?? '',
      role: row['role'] ?? 'student',
      photoUrl: row['photo_url'],
      hasCompletedOnboarding: row['has_completed_onboarding'] ?? false,
      grade: row['grade'],
      schoolName: row['school_name'],
      interestField: row['interest_field'],
      curiosityField: row['curiosity_field'],
      marks: row['marks'],
      mbtiProfile: row['mbti_profile'],
      parentEmail: row['parent_email'],
      city: row['city'],
      specialization: row['specialization'],
      rating: (row['rating'] as num?)?.toDouble(),
      reviewCount: row['review_count'],
      experience: row['experience'],
    );
  }

  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      id: entity.id,
      email: entity.email,
      name: entity.name,
      role: entity.role,
      photoUrl: entity.photoUrl,
      hasCompletedOnboarding: entity.hasCompletedOnboarding,
      grade: entity.grade,
      schoolName: entity.schoolName,
      interestField: entity.interestField,
      curiosityField: entity.curiosityField,
      marks: entity.marks,
      mbtiProfile: entity.mbtiProfile,
      parentEmail: entity.parentEmail,
      city: entity.city,
      specialization: entity.specialization,
      rating: entity.rating,
      reviewCount: entity.reviewCount,
      experience: entity.experience,
    );
  }

  // ── To Supabase row ──────────────────────────────────────────────────────
  Map<String, dynamic> toSupabase() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'role': role,
      'photo_url': photoUrl,
      'has_completed_onboarding': hasCompletedOnboarding,
      'grade': grade,
      'school_name': schoolName,
      'interest_field': interestField,
      'curiosity_field': curiosityField,
      'marks': marks,
      'mbti_profile': mbtiProfile,
      'parent_email': parentEmail,
      'city': city,
      'specialization': specialization,
      'rating': rating,
      'review_count': reviewCount,
      'experience': experience,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  // ── Legacy Firestore method (kept for backward compat if needed) ──────────
  Map<String, dynamic> toDocument() {
    return {
      'email': email,
      'name': name,
      'role': role,
      'photoUrl': photoUrl,
      'hasCompletedOnboarding': hasCompletedOnboarding,
      'grade': grade,
      'schoolName': schoolName,
      'interestField': interestField,
      'curiosityField': curiosityField,
      'marks': marks,
      'mbtiProfile': mbtiProfile,
      'parentEmail': parentEmail,
      'city': city,
      'specialization': specialization,
      'rating': rating,
      'reviewCount': reviewCount,
      'experience': experience,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    String? role,
    String? photoUrl,
    bool? hasCompletedOnboarding,
    String? grade,
    String? schoolName,
    String? interestField,
    String? curiosityField,
    String? marks,
    String? mbtiProfile,
    String? parentEmail,
    String? city,
    String? specialization,
    double? rating,
    int? reviewCount,
    int? experience,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
      photoUrl: photoUrl ?? this.photoUrl,
      hasCompletedOnboarding: hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      grade: grade ?? this.grade,
      schoolName: schoolName ?? this.schoolName,
      interestField: interestField ?? this.interestField,
      curiosityField: curiosityField ?? this.curiosityField,
      marks: marks ?? this.marks,
      mbtiProfile: mbtiProfile ?? this.mbtiProfile,
      parentEmail: parentEmail ?? this.parentEmail,
      city: city ?? this.city,
      specialization: specialization ?? this.specialization,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      experience: experience ?? this.experience,
    );
  }
}
