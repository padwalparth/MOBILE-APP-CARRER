import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Resource {
  final String id;
  final String title;
  final String url;
  final String description;
  final List<String> tags;
  final int upvotes;
  final String postedBy;
  final DateTime createdAt;
  final List<String> upvotedBy; // User IDs to prevent duplicate votes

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

  factory Resource.fromMap(String id, Map<String, dynamic> data) {
    return Resource(
      id: id,
      title: data['title'] ?? '',
      url: data['url'] ?? '',
      description: data['description'] ?? '',
      tags: List<String>.from(data['tags'] ?? []),
      upvotes: data['upvotes'] ?? 0,
      postedBy: data['postedBy'] ?? 'Unknown',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      upvotedBy: List<String>.from(data['upvotedBy'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'url': url,
      'description': description,
      'tags': tags,
      'upvotes': upvotes,
      'postedBy': postedBy,
      'createdAt': FieldValue.serverTimestamp(),
      'upvotedBy': upvotedBy,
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
    _listenToResources();
  }

  void _listenToResources() {
    FirebaseFirestore.instance.collection('resources').snapshots().listen(
      (snapshot) {
        final resources = snapshot.docs.map((doc) => Resource.fromMap(doc.id, doc.data())).toList();
        if (mounted) {
          state = state.copyWith(resources: resources, isLoading: false);
        }
      },
      onError: (e) {
        if (mounted) {
          state = state.copyWith(error: e.toString(), isLoading: false);
        }
      },
    );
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
      await FirebaseFirestore.instance.collection('resources').add(resource.toMap());
    } catch (e) {
      state = state.copyWith(error: 'Failed to add resource: $e');
    }
  }

  Future<void> toggleUpvote(String resourceId, String userId) async {
    try {
      final ref = FirebaseFirestore.instance.collection('resources').doc(resourceId);
      
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final snapshot = await transaction.get(ref);
        if (!snapshot.exists) return;

        final currentUpvotedBy = List<String>.from(snapshot.data()?['upvotedBy'] ?? []);
        final currentUpvotes = snapshot.data()?['upvotes'] ?? 0;

        if (currentUpvotedBy.contains(userId)) {
          transaction.update(ref, {
            'upvotedBy': FieldValue.arrayRemove([userId]),
            'upvotes': currentUpvotes - 1,
          });
        } else {
          transaction.update(ref, {
            'upvotedBy': FieldValue.arrayUnion([userId]),
            'upvotes': currentUpvotes + 1,
          });
        }
      });
    } catch (e) {
      state = state.copyWith(error: 'Failed to upvote: $e');
    }
  }

  Future<void> deleteResource(String resourceId) async {
    try {
      await FirebaseFirestore.instance.collection('resources').doc(resourceId).delete();
    } catch (e) {
      state = state.copyWith(error: 'Failed to delete resource: $e');
    }
  }
}

final resourceVaultProvider = StateNotifierProvider<ResourceVaultNotifier, ResourceVaultState>((ref) {
  return ResourceVaultNotifier();
});
