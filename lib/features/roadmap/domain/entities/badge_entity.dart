import 'package:equatable/equatable.dart';

class BadgeEntity extends Equatable {
  final String id;
  final String name;
  final String description;
  final String iconName; // Material icon name reference
  final DateTime? earnedAt;
  final bool isEarned;

  const BadgeEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.iconName,
    this.earnedAt,
    this.isEarned = false,
  });

  BadgeEntity copyWith({
    String? id,
    String? name,
    String? description,
    String? iconName,
    DateTime? earnedAt,
    bool? isEarned,
  }) {
    return BadgeEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      iconName: iconName ?? this.iconName,
      earnedAt: earnedAt ?? this.earnedAt,
      isEarned: isEarned ?? this.isEarned,
    );
  }

  @override
  List<Object?> get props => [id, name, description, iconName, earnedAt, isEarned];
}
