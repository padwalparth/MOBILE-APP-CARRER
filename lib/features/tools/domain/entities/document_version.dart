class DocumentVersion {
  final String id;
  final String content;
  final DateTime timestamp;
  final int? score;

  const DocumentVersion({
    required this.id,
    required this.content,
    required this.timestamp,
    this.score,
  });

  factory DocumentVersion.fromJson(Map<String, dynamic> json, String documentId) {
    return DocumentVersion(
      id: documentId,
      content: json['content'] ?? '',
      timestamp: json['timestamp'] != null 
          ? DateTime.parse(json['timestamp'])
          // Fallback if timestamp missing
          : DateTime.now(),
      score: json['score'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'content': content,
      'timestamp': timestamp.toIso8601String(),
      'score': score,
    };
  }
}
