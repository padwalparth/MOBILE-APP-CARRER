class InterestGraphService {
  /// Defines relationships between career clusters.
  /// Keys are primary interests, values are related clusters with weight (0.0 to 1.0).
  static const Map<String, Map<String, double>> careerAdjacency = {
    'Software Engineering': {
      'Data Science': 0.8,
      'Product Management': 0.7,
      'Cybersecurity': 0.6,
      'Game Development': 0.5,
      'UX Design': 0.4,
    },
    'Data Science': {
      'AI/ML Engineering': 0.9,
      'Quantitative Finance': 0.8,
      'Business Analytics': 0.7,
      'Actuarial Science': 0.6,
    },
    'Medical/MBBS': {
      'Biotech Research': 0.7,
      'Healthcare Management': 0.6,
      'Medical Informatics': 0.5,
      'Public Health': 0.5,
    },
    'Finance/Commerce': {
      'Investment Banking': 0.9,
      'FinTech': 0.8,
      'Entrepreneurship': 0.6,
      'Accounting': 0.7,
    },
    'Arts/Design': {
      'UX/UI Design': 0.8,
      'Digital Marketing': 0.6,
      'Architecture': 0.5,
      'Animation': 0.7,
    },
  };

  /// Returns related career paths based on a set of interests.
  static List<String> getRelatedClusters(List<String> currentInterests) {
    final Map<String, double> suggestions = {};

    for (var interest in currentInterests) {
      if (careerAdjacency.containsKey(interest)) {
        careerAdjacency[interest]!.forEach((related, weight) {
          suggestions[related] = (suggestions[related] ?? 0.0) + weight;
        });
      }
    }

    // Sort by weight
    final sorted = suggestions.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sorted.map((e) => e.key).toList();
  }

  /// Injects graph context into a system prompt.
  static String getGraphContextPrompt(List<String> userInterests) {
    final related = getRelatedClusters(userInterests);
    if (related.isEmpty) return "";

    return "\n\nCRITICAL CONTEXT (Interest Graph): This student shows strong latent interest in ${related.take(3).join(', ')}. "
        "When making recommendations, consider these adjacent fields to provide a more holistic career discovery experience.";
  }
}
