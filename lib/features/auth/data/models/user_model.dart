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
  });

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
    );
  }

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
    );
  }
}
