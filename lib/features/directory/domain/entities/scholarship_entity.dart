import 'package:equatable/equatable.dart';

class ScholarshipEntity extends Equatable {
  final String id;
  final String title;
  final String provider; // e.g., "Maharashtra Govt (MahaDBT)"
  final String amount; // e.g., "Full Tuition Fee" or "₹50,000"
  final String eligibility;
  final String deadline;
  final String applyUrl;
  final String category; // e.g., "SC/ST", "Merit-based", "EBC"

  const ScholarshipEntity({
    required this.id,
    required this.title,
    required this.provider,
    required this.amount,
    required this.eligibility,
    required this.deadline,
    required this.applyUrl,
    required this.category,
  });

  @override
  List<Object?> get props => [id, title, provider, amount, eligibility, deadline, applyUrl, category];
}
