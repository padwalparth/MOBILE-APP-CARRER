import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String id;
  final String email;
  final String name;
  final String role; // 'student', 'admin', 'counselor'
  final String? photoUrl;
  final bool hasCompletedOnboarding;
  final String? grade;
  final String? schoolName;
  final String? interestField;
  final String? curiosityField;
  final String? marks;

  final String? mbtiProfile;
  final String? parentEmail;
  final String? city;

  // Counselor Specific Fields
  final String? specialization;
  final double? rating;
  final int? reviewCount;
  final int? experience;

  const UserEntity({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.photoUrl,
    this.hasCompletedOnboarding = false,
    this.grade,
    this.schoolName,
    this.interestField,
    this.curiosityField,
    this.marks,
    this.mbtiProfile,
    this.parentEmail,
    this.city,
    this.specialization,
    this.rating,
    this.reviewCount,
    this.experience,
  });

  @override
  List<Object?> get props => [
        id,
        email,
        name,
        role,
        photoUrl,
        hasCompletedOnboarding,
        grade,
        schoolName,
        interestField,
        curiosityField,
        marks,
        mbtiProfile,
        parentEmail,
        city,
        specialization,
        rating,
        reviewCount,
        experience,
      ];
}
