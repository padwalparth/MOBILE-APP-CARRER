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
  });

  @override
  List<Object?> get props => [id, email, name, role, photoUrl, hasCompletedOnboarding, grade, schoolName, interestField];
}
