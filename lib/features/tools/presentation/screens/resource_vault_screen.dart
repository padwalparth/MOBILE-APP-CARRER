import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:flutter_animate/flutter_animate.dart';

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
    'All', 'Engineering', 'Medical', 'Coding', 'Design', 'UPSC', 'Soft Skills', 'Finance', 'Startup'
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
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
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
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Resource Vault',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: Colors.white, letterSpacing: -0.5),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => context.pop(),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort_rounded, color: Colors.white),
            onSelected: (val) => notifier.setSort(val),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'new', child: Text('Newest First', style: TextStyle(color: Colors.white))),
              const PopupMenuItem(value: 'top', child: Text('Top Rated', style: TextStyle(color: Colors.white))),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Search & Filter Header
          Container(
             padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
             child: Column(
                children: [
                   Container(
                     decoration: BoxDecoration(
                       color: AppColors.surface,
                       borderRadius: BorderRadius.circular(20),
                       border: Border.all(color: AppColors.glassBorder),
                     ),
                     child: TextField(
                        controller: _searchController,
                        style: const TextStyle(
                          color: Colors.black, 
                          fontSize: 15
                        ),
                        cursorColor: AppColors.primary,
                        decoration: InputDecoration(
                           hintText: 'Search tutorials, books, tools...',
                           hintStyle: TextStyle(color: Colors.black.withOpacity(0.3), fontSize: 14),
                           prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary, size: 20),
                           border: InputBorder.none,
                           contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        ),
                        onChanged: (val) => notifier.setSearchQuery(val),
                     ),
                   ),
                   const SizedBox(height: 16),
                   SizedBox(
                      height: 38,
                      child: ListView.builder(
                         scrollDirection: Axis.horizontal,
                         itemCount: _tags.length,
                         physics: const BouncingScrollPhysics(),
                         itemBuilder: (context, index) {
                            final tag = _tags[index];
                            final isSelected = state.selectedTag == tag;
                            return Padding(
                               padding: const EdgeInsets.only(right: 10),
                               child: GestureDetector(
                                 onTap: () => notifier.setFilter(tag),
                                 child: Container(
                                   padding: const EdgeInsets.symmetric(horizontal: 16),
                                   alignment: Alignment.center,
                                   decoration: BoxDecoration(
                                     color: isSelected ? AppColors.primary : AppColors.surface,
                                     borderRadius: BorderRadius.circular(12),
                                     border: Border.all(color: isSelected ? AppColors.primary : AppColors.glassBorder),
                                   ),
                                   child: Text(
                                     tag, 
                                     style: TextStyle(
                                       fontSize: 12, 
                                       fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                       color: isSelected ? Colors.white : Colors.white54,
                                     )
                                   ),
                                 ),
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
              ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
              : state.filteredResources.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.auto_awesome_rounded, size: 48, color: Colors.white.withOpacity(0.1)),
                        const SizedBox(height: 16),
                        const Text('No resources found', style: TextStyle(color: Colors.white38, fontSize: 16, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                    physics: const BouncingScrollPhysics(),
                    itemCount: state.filteredResources.length,
                    itemBuilder: (context, index) {
                      final resource = state.filteredResources[index];
                      return _buildResourceCard(context, resource).animate().fadeIn(delay: (index * 50).ms).slideY(begin: 0.1);
                    },
                  ),
          )
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: _showAddResourceSheet,
          backgroundColor: Colors.transparent,
          elevation: 0,
          icon: const Icon(Icons.add_rounded, color: Colors.white),
          label: const Text('SHARE RESOURCE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1)),
        ),
      ),
    );
  }

  Widget _buildResourceCard(BuildContext context, Resource doc) {
    final user = ref.watch(authStateChangesProvider).value;
    final uid = user?.id;
    final hasUpvoted = uid != null ? doc.upvotedBy.contains(uid) : false;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.glassBorder),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Upvote Column
          Column(
            children: [
              IconButton(
                icon: Icon(Icons.keyboard_arrow_up_rounded, 
                  color: hasUpvoted ? AppColors.primary : Colors.white30, 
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
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  color: hasUpvoted ? AppColors.primary : Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(width: 20),
          
          // Content Column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(doc.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: Colors.white, letterSpacing: -0.5)),
                const SizedBox(height: 8),
                Text(doc.description, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13, height: 1.5), maxLines: 3, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 16),
                
                // Tags Row
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: doc.tags.map((tag) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1), 
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                    ),
                    child: Text(tag.toUpperCase(), style: const TextStyle(color: AppColors.primary, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                  )).toList(),
                ),
                const SizedBox(height: 20),
                
                // Meta Row
                Row(
                  children: [
                    Icon(Icons.person_rounded, size: 14, color: Colors.white.withOpacity(0.3)),
                    const SizedBox(width: 6),
                    Expanded(child: Text(doc.postedBy, style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.3), fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
                    const SizedBox(width: 12),
                    Text(timeago.format(doc.createdAt), style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.3), fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 16),
                
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    backgroundColor: Colors.white.withOpacity(0.05),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: BorderSide(color: AppColors.glassBorder)),
                  ),
                  onPressed: () async {
                     final uri = Uri.parse(doc.url);
                      if (await canLaunchUrl(uri)) {
                         await launchUrl(uri, mode: LaunchMode.externalApplication);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open link.')));
                     }
                  },
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('VISIT SOURCE', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
                      SizedBox(width: 8),
                      Icon(Icons.open_in_new_rounded, size: 12, color: Colors.white),
                    ],
                  ),
                ),
              ],
            ),
          )
        ],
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

  final List<String> _tags = ['Engineering', 'Medical', 'Coding', 'Design', 'UPSC', 'Soft Skills', 'Finance', 'Startup'];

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
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('SHARE RESOURCE', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -0.5)),
          const SizedBox(height: 8),
          Text('Help the community discover great content.', style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 13, height: 1.5)),
          const SizedBox(height: 32),
          
          _buildField('TITLE', _titleController, 'e.g. Free Harvard CS50 Course'),
          const SizedBox(height: 20),
          _buildField('LINK (URL)', _urlController, 'https://...', keyboardType: TextInputType.url),
          const SizedBox(height: 20),
          _buildField('DESCRIPTION', _descController, 'What makes this worth sharing?', maxLines: 3),
          const SizedBox(height: 20),
          
          const Text('CATEGORY', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 10, color: AppColors.primary, letterSpacing: 1.5)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.glassBorder)),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedTag,
                dropdownColor: AppColors.surface,
                style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
                items: _tags.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                onChanged: (val) => setState(() => _selectedTag = val!),
              ),
            ),
          ),
          const SizedBox(height: 40),
          
          ElevatedButton(
            onPressed: _isLoading ? null : _submit,
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.zero,
              backgroundColor: Colors.transparent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              elevation: 0,
            ),
            child: Ink(
              decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(20)),
              child: Container(
                height: 56,
                alignment: Alignment.center,
                child: _isLoading 
                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                  : const Text('POST TO VAULT', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 1)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, String hint, {TextInputType keyboardType = TextInputType.text, int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 10, color: AppColors.primary, letterSpacing: 1.5)),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.glassBorder)),
          child: TextField(
            controller: controller,
            maxLines: maxLines,
            keyboardType: keyboardType,
            style: const TextStyle(
              color: Colors.black, 
              fontSize: 15
            ),
            cursorColor: AppColors.primary,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Colors.black.withOpacity(0.3), fontSize: 14),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
        ),
      ],
    );
  }
}
