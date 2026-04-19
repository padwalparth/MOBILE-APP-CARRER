import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Resource {
  final String id;
  final String title;
  final String url;
  final String description;
  final List<String> tags;
  final int upvotes;
  final String postedBy;
  final DateTime createdAt;
  final List<String> upvotedBy;

  Resource({
    required this.id,
    required this.title,
    required this.url,
    required this.description,
    required this.tags,
    required this.upvotes,
    required this.postedBy,
    required this.createdAt,
    required this.upvotedBy,
  });

  factory Resource.fromSupabase(Map<String, dynamic> row) {
    return Resource(
      id: row['id']?.toString() ?? '',
      title: row['title'] ?? '',
      url: row['url'] ?? '',
      description: row['description'] ?? '',
      tags: row['tags'] is List ? List<String>.from(row['tags']) : [],
      upvotes: row['upvotes'] ?? 0,
      postedBy: row['posted_by'] ?? 'Unknown',
      createdAt: DateTime.tryParse(row['created_at'] ?? '') ?? DateTime.now(),
      upvotedBy: row['upvoted_by'] is List ? List<String>.from(row['upvoted_by']) : [],
    );
  }

  Map<String, dynamic> toSupabase() {
    return {
      'title': title,
      'url': url,
      'description': description,
      'tags': tags,
      'upvotes': upvotes,
      'posted_by': postedBy,
      'upvoted_by': upvotedBy,
    };
  }
}

class ResourceVaultState {
  final List<Resource> resources;
  final bool isLoading;
  final String? error;
  final String searchQuery;
  final String selectedTag;
  final String sortBy; // 'top' or 'new'

  const ResourceVaultState({
    this.resources = const [],
    this.isLoading = true,
    this.error,
    this.searchQuery = '',
    this.selectedTag = 'All',
    this.sortBy = 'new',
  });

  ResourceVaultState copyWith({
    List<Resource>? resources,
    bool? isLoading,
    String? error,
    String? searchQuery,
    String? selectedTag,
    String? sortBy,
  }) {
    return ResourceVaultState(
      resources: resources ?? this.resources,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedTag: selectedTag ?? this.selectedTag,
      sortBy: sortBy ?? this.sortBy,
    );
  }

  List<Resource> get filteredResources {
    var filtered = resources;

    if (selectedTag != 'All') {
      filtered = filtered.where((r) => r.tags.contains(selectedTag)).toList();
    }

    if (searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      filtered = filtered.where((r) =>
          r.title.toLowerCase().contains(query) ||
          r.description.toLowerCase().contains(query)).toList();
    }

    if (sortBy == 'new') {
      filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } else {
      filtered.sort((a, b) => b.upvotes.compareTo(a.upvotes));
    }

    return filtered;
  }
}

class ResourceVaultNotifier extends StateNotifier<ResourceVaultState> {
  ResourceVaultNotifier() : super(const ResourceVaultState()) {
    _fetchResources();
  }

  Future<void> _fetchResources() async {
    final supabase = Supabase.instance.client;
    
    try {
      final response = await supabase
          .from('resources')
          .select()
          .order('created_at', ascending: false);

      final List<dynamic> data = response as List<dynamic>;
      final resources = data.map((row) => Resource.fromSupabase(row as Map<String, dynamic>)).toList();
      
      if (mounted) {
        state = state.copyWith(resources: resources, isLoading: false);
      }
    } catch (e) {
      if (mounted) {
        // CURATED FALLBACKS (Specialized Engineering & Medical Only)
        final curatedResources = [
          Resource(
            id: 'mit001',
            title: 'MIT OpenCourseWare: Engineering Basics',
            url: 'https://ocw.mit.edu/courses/engineering/',
            description: 'The foundation of modern engineering. Access free lecture notes, exams, and videos from MIT faculty.',
            tags: ['Engineering'],
            upvotes: 1240,
            postedBy: 'PathwayIQ Team',
            createdAt: DateTime.now().subtract(const Duration(days: 2)),
            upvotedBy: [],
          ),
          Resource(
            id: 'gfg001',
            title: 'GeeksforGeeks: Engineering Portal',
            url: 'https://www.geeksforgeeks.org/engineering-tuitions/',
            description: 'Comprehensive tutorials on Data Structures, Algorithms, and Core Engineering subjects for students.',
            tags: ['Engineering', 'Coding'],
            upvotes: 950,
            postedBy: 'PathwayIQ Team',
            createdAt: DateTime.now().subtract(const Duration(days: 5)),
            upvotedBy: [],
          ),
          Resource(
            id: 'med001',
            title: 'Khan Academy: MCAT & Medical Prep',
            url: 'https://www.khanacademy.org/test-prep/mcat',
            description: 'Master clinical medicine and prep for medical entrance exams with high-quality video tutorials.',
            tags: ['Medical'],
            upvotes: 1120,
            postedBy: 'PathwayIQ Team',
            createdAt: DateTime.now().subtract(const Duration(days: 1)),
            upvotedBy: [],
          ),
          Resource(
            id: 'med002',
            title: 'NIH: National Library of Medicine',
            url: 'https://www.nlm.nih.gov/medlineplus/',
            description: 'The world\'s largest medical library. Trusted health information and research updates for medical aspirants.',
            tags: ['Medical'],
            upvotes: 890,
            postedBy: 'PathwayIQ Team',
            createdAt: DateTime.now().subtract(const Duration(days: 10)),
            upvotedBy: [],
          ),
          Resource(
            id: 'cs50',
            title: 'Harvard CS50: Computer Science',
            url: 'https://learning.edx.org/course/course-v1:HarvardX+CS50+Computer-Science/home',
            description: 'The gold standard for starting your journey into programming and engineering logic.',
            tags: ['Coding', 'Engineering'],
            upvotes: 2450,
            postedBy: 'PathwayIQ Team',
            createdAt: DateTime.now().subtract(const Duration(days: 20)),
            upvotedBy: [],
          ),
        ];
        state = state.copyWith(resources: curatedResources, error: null, isLoading: false);
      }
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setFilter(String tag) {
    state = state.copyWith(selectedTag: tag);
  }

  void setSort(String sortMethod) {
    state = state.copyWith(sortBy: sortMethod);
  }

  Future<void> addResource(Resource resource) async {
    try {
      final supabase = Supabase.instance.client;
      await supabase.from('resources').insert(resource.toSupabase());
      _fetchResources();
    } catch (e) {
      state = state.copyWith(error: 'Failed to add resource: $e');
    }
  }

  Future<void> toggleUpvote(String resourceId, String userId) async {
    try {
      final supabase = Supabase.instance.client;
      final resource = state.resources.firstWhere((r) => r.id == resourceId);
      final hasUpvoted = resource.upvotedBy.contains(userId);
      
      final newUpvotedBy = List<String>.from(resource.upvotedBy);
      final newUpvotes = hasUpvoted ? resource.upvotes - 1 : resource.upvotes + 1;
      
      if (hasUpvoted) {
        newUpvotedBy.remove(userId);
      } else {
        newUpvotedBy.add(userId);
      }

      await supabase.from('resources').update({
        'upvotes': newUpvotes,
        'upvoted_by': newUpvotedBy,
      }).eq('id', resourceId);
      
      _fetchResources();
    } catch (e) {
      state = state.copyWith(error: 'Failed to upvote: $e');
    }
  }

  Future<void> deleteResource(String resourceId) async {
    try {
      final supabase = Supabase.instance.client;
      await supabase.from('resources').delete().eq('id', resourceId);
      _fetchResources();
    } catch (e) {
      state = state.copyWith(error: 'Failed to delete resource: $e');
    }
  }
}

final resourceVaultProvider = StateNotifierProvider<ResourceVaultNotifier, ResourceVaultState>((ref) {
  return ResourceVaultNotifier();
});
