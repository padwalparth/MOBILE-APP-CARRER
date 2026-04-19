import 'package:equatable/equatable.dart';

class CareerRecommendation extends Equatable {
  final String name;
  final String explanation;
  final double confidenceScore; // 0.0 to 1.0
  final List<String> insights; // SHAP-like feature importance chips
  final String? counterfactual; // "What If" scenario

  const CareerRecommendation({
    required this.name,
    required this.explanation,
    required this.confidenceScore,
    this.insights = const [],
    this.counterfactual,
  });

  @override
  List<Object?> get props => [name, explanation, confidenceScore, insights, counterfactual];

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'explanation': explanation,
      'confidenceScore': confidenceScore,
      'insights': insights,
      'counterfactual': counterfactual,
    };
  }

  factory CareerRecommendation.fromMap(Map<String, dynamic> map) {
    return CareerRecommendation(
      name: map['name'] ?? '',
      explanation: map['explanation'] ?? '',
      confidenceScore: (map['confidenceScore'] ?? 0.0).toDouble(),
      insights: List<String>.from(map['insights'] ?? []),
      counterfactual: map['counterfactual'],
    );
  }
}
