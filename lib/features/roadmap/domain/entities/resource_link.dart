import 'package:equatable/equatable.dart';

enum ResourceType { book, video, website, course }

class ResourceLink extends Equatable {
  final String title;
  final String url;
  final ResourceType type;

  const ResourceLink({
    required this.title,
    required this.url,
    required this.type,
  });

  @override
  List<Object?> get props => [title, url, type];
}
