import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:timeago/timeago.dart' as timeago;

import 'package:ai_career_guide/core/theme/colors.dart';
import 'package:ai_career_guide/features/tools/presentation/providers/resource_vault_provider.dart';
import 'package:ai_career_guide/features/auth/presentation/providers/auth_provider.dart';

class ResourceVaultScreen extends ConsumerStatefulWidget {
  const ResourceVaultScreen({super.key});

  @override
  ConsumerState<ResourceVaultScreen> createState() => _ResourceVaultScreenState();
}

class _ResourceVaultScreenState extends ConsumerState<ResourceVaultScreen> {
  final _searchController = TextEditingController();

  final List<String> _tags = [
    'All', 'Coding', 'Design', 'Medical', 'UPSC', 'Soft Skills', 'Finance', 'Startup'
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddResourceSheet() {
    final user = ref.read(authStateChangesProvider).value;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to share resources!')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: const AddResourceForm(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(resourceVaultProvider);
    final notifier = ref.read(resourceVaultProvider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5), // Light gray bg like a forum
      appBar: AppBar(
        title: const Text('Resource Vault 📚', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            onSelected: (val) => notifier.setSort(val),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'new', child: Text('Newest First')),
              const PopupMenuItem(value: 'top', child: Text('Top Rated')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Search & Filter Header
          Container(
             color: Colors.white,
             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
             child: Column(
                children: [
                   TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                         hintText: 'Search tutorials, books, tools...',
                         prefixIcon: const Icon(Icons.search, color: Colors.grey),
                         filled: true,
                         fillColor: Colors.grey.shade100,
                         contentPadding: const EdgeInsets.all(0),
                         border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide.none,
                         ),
                      ),
                      onChanged: (val) => notifier.setSearchQuery(val),
                   ),
                   const SizedBox(height: 12),
                   SizedBox(
                      height: 36,
                      child: ListView.builder(
                         scrollDirection: Axis.horizontal,
                         itemCount: _tags.length,
                         itemBuilder: (context, index) {
                            final tag = _tags[index];
                            final isSelected = state.selectedTag == tag;
                            return Padding(
                               padding: const EdgeInsets.only(right: 8),
                               child: ChoiceChip(
                                  label: Text(tag, style: TextStyle(fontSize: 12, color: isSelected ? Colors.white : Colors.black87)),
                                  selected: isSelected,
                                  selectedColor: AppColors.primary,
                                  backgroundColor: Colors.grey.shade200,
                                  onSelected: (_) => notifier.setFilter(tag),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                  showCheckmark: false,
                               ),
                            );
                         },
                      ),
                   ),
                ],
             ),
          ),
          
          // Resource List
          Expanded(
            child: state.isLoading
              ? const Center(child: CircularProgressIndicator())
              : state.filteredResources.isEmpty
                ? const Center(child: Text('No resources found in this category. Be the first to add one! 🚀', textAlign: TextAlign.center))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.filteredResources.length,
                    itemBuilder: (context, index) {
                      final resource = state.filteredResources[index];
                      return _buildResourceCard(context, resource);
                    },
                  ),
          )
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddResourceSheet,
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Share Resource', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildResourceCard(BuildContext context, Resource doc) {
    final user = ref.watch(authStateChangesProvider).value;
    final uid = user?.id;
    final hasUpvoted = uid != null ? doc.upvotedBy.contains(uid) : false;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Upvote Column
            Column(
              children: [
                IconButton(
                  icon: Icon(Icons.keyboard_arrow_up_rounded, 
                    color: hasUpvoted ? AppColors.primary : Colors.grey, 
                    size: 32),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () {
                    if (uid == null) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Login to upvote!')));
                      return;
                    }
                    ref.read(resourceVaultProvider.notifier).toggleUpvote(doc.id, uid);
                  },
                ),
                Text(
                  '${doc.upvotes}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: hasUpvoted ? AppColors.primary : Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            
            // Content Column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(doc.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(doc.description, style: const TextStyle(color: Colors.black54, fontSize: 13), maxLines: 3, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 12),
                  
                  // Tags Row
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: doc.tags.map((tag) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                      child: Text(tag, style: const TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.bold)),
                    )).toList(),
                  ),
                  const SizedBox(height: 12),
                  
                  // Meta Row
                  Row(
                    children: [
                      const Icon(Icons.person_outline, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(doc.postedBy, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      const SizedBox(width: 12),
                      const Icon(Icons.access_time, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(timeago.format(doc.createdAt), style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      const Spacer(),
                      
                      // Open Link Button
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          backgroundColor: AppColors.primary.withValues(alpha: 0.05),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: const Icon(Icons.open_in_new, size: 14, color: AppColors.primary),
                        label: const Text('Visit', style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.bold)),
                        onPressed: () async {
                           final uri = Uri.parse(doc.url);
                           if (await canLaunchUrl(uri)) {
                              await launchUrl(uri);
                           } else {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open link.')));
                           }
                        },
                      )
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

// ─── Add Resource Form ────────────────────────────────────────────────────────

class AddResourceForm extends ConsumerStatefulWidget {
  const AddResourceForm({super.key});

  @override
  ConsumerState<AddResourceForm> createState() => _AddResourceFormState();
}

class _AddResourceFormState extends ConsumerState<AddResourceForm> {
  final _titleController = TextEditingController();
  final _urlController = TextEditingController();
  final _descController = TextEditingController();
  String _selectedTag = 'Coding';
  bool _isLoading = false;

  final List<String> _tags = ['Coding', 'Design', 'Medical', 'UPSC', 'Soft Skills', 'Finance', 'Startup'];

  @override
  void dispose() {
    _titleController.dispose();
    _urlController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_titleController.text.isEmpty || _urlController.text.isEmpty) return;
    
    setState(() => _isLoading = true);
    
    final user = ref.read(authStateChangesProvider).value;
    
    final resource = Resource(
      id: '', // Will be assigned by Firestore
      title: _titleController.text.trim(),
      url: _urlController.text.trim(),
      description: _descController.text.trim(),
      tags: [_selectedTag],
      upvotes: 1, // Start with 1 upvote from the creator
      postedBy: user?.name ?? 'Anonymous Student',
      createdAt: DateTime.now(),
      upvotedBy: [user?.id ?? ''],
    );

    await ref.read(resourceVaultProvider.notifier).addResource(resource);
    
    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Share a Resource 🚀', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Help the community by sharing courses, articles, or tools that helped you.', style: TextStyle(color: Colors.grey, fontSize: 14)),
          const SizedBox(height: 24),
          
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Title', hintText: 'e.g. CS50 Harvard Free Course', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _urlController,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(labelText: 'Link (URL)', hintText: 'https://...', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _descController,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Why is this good? (Description)', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _selectedTag,
            decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
            items: _tags.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
            onChanged: (val) => setState(() => _selectedTag = val!),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _isLoading ? null : _submit,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: _isLoading 
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : const Text('Post to Vault', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
