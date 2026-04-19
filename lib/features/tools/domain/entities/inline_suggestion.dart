class InlineSuggestion {
  final String originalText;
  final String suggestedText;
  final String reason;

  const InlineSuggestion({
    required this.originalText,
    required this.suggestedText,
    required this.reason,
  });

  factory InlineSuggestion.fromJson(Map<String, dynamic> json) {
    return InlineSuggestion(
      originalText: json['original_text'] ?? '',
      suggestedText: json['suggested_text'] ?? '',
      reason: json['reason'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'original_text': originalText,
      'suggested_text': suggestedText,
      'reason': reason,
    };
  }
}
