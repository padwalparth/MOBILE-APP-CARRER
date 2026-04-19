import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ai_career_guide/features/tools/presentation/providers/sop_provider.dart';
import 'package:ai_career_guide/core/theme/colors.dart';
import 'package:ai_career_guide/core/services/open_router_service.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:ai_career_guide/features/tools/domain/entities/inline_suggestion.dart';
import 'package:ai_career_guide/features/tools/domain/entities/document_version.dart';
import 'package:ai_career_guide/features/tools/presentation/widgets/inline_suggestion_editor.dart';
import 'package:ai_career_guide/features/tools/presentation/widgets/version_history_drawer.dart';
import 'package:ai_career_guide/features/tools/presentation/widgets/template_selector_sheet.dart';
import 'package:ai_career_guide/features/tools/data/repositories/tools_firestore_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SopAssistantScreen extends ConsumerStatefulWidget {
  const SopAssistantScreen({super.key});

  @override
  ConsumerState<SopAssistantScreen> createState() => _SopAssistantScreenState();
}

class _SopAssistantScreenState extends ConsumerState<SopAssistantScreen> {
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _targetController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void dispose() {
    _controller.dispose();
    _targetController.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    await ref.read(sopProvider.notifier).loadHistory();
    _scaffoldKey.currentState?.openEndDrawer();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(sopProvider);
    final notifier = ref.read(sopProvider.notifier);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      endDrawer: VersionHistoryDrawer(
        versions: state.history,
        onRestore: (version) {
          setState(() {
            _controller.text = version.content;
          });
          notifier.reset();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Restored previous draft.', style: TextStyle(fontWeight: FontWeight.w700)),
              backgroundColor: AppColors.primary,
            ),
          );
        },
      ),
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'AI SOP Professional',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: Colors.white, letterSpacing: -0.5),
        ),
        actions: [
          state.isLoadingHistory 
            ? const Padding(
                padding: EdgeInsets.only(right: 16.0),
                child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2)),
              )
            : IconButton(
                icon: const Icon(Icons.history_rounded, color: AppColors.primary),
                onPressed: _loadHistory,
              ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Target Field Input
            const Text(
              'Target Course/Field',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.primary, letterSpacing: 1),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white, // Ensure white background as per screenshot
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary.withOpacity(0.2)),
              ),
              child: TextField(
                controller: _targetController,
                style: const TextStyle(color: Colors.black, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'e.g. MS in Data Science',
                  hintStyle: TextStyle(color: Colors.black.withOpacity(0.3), fontSize: 13),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            if (state.isMismatch) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.error.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_rounded, color: AppColors.error, size: 20),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'SOP MISMATCH DETECTED',
                        style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1),
                      ),
                    ),
                  ],
                ),
              ).animate().shake(),
              const SizedBox(height: 24),
            ],

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Your SOP Draft',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.primary, letterSpacing: 1),
                ),
                GestureDetector(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => TemplateSelectorSheet(
                        category: 'sops',
                        onSelect: (content) {
                          setState(() {
                            _controller.text = content;
                          });
                          notifier.reset();
                        },
                      ),
                    );
                  },
                  child: const Text(
                    'USE TEMPLATE',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 10,
                      color: AppColors.primary,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.glassBorder),
              ),
              child: TextField(
                controller: _controller,
                maxLines: 12,
                style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black, 
                  fontSize: 15, 
                  height: 1.5
                ),
                decoration: InputDecoration(
                  hintText: 'Paste your draft here and let AI refine your academic narrative...',
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 14),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(20),
                ),
              ),
            ).animate().fadeIn().slideY(begin: 0.1),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: state.isLoading ? null : () => notifier.optimizeSop(_controller.text, _targetController.text),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                elevation: 0,
              ),
              child: Ink(
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Container(
                  height: 56,
                  alignment: Alignment.center,
                  child: state.isLoading 
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white)) 
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 20),
                            SizedBox(width: 12),
                            Text('OPTIMIZE DRAFT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14, letterSpacing: 1)),
                          ],
                        ),
                ),
              ),
            ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
            if (state.suggestions.isNotEmpty) ...[
              const SizedBox(height: 48),
              const Text(
                'SUGGESTIONS (TAP TO PREVIEW)',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: AppColors.accent, letterSpacing: 1.5),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
                ),
                child: InlineSuggestionEditor(
                  text: _controller.text,
                  suggestions: state.suggestions,
                  onApply: (newText, applied) {
                    setState(() {
                      _controller.text = newText;
                    });
                    notifier.removeSuggestion(applied);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Suggestion Applied!', style: TextStyle(fontWeight: FontWeight.w700)),
                        backgroundColor: AppColors.success,
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  onIgnore: (ignored) {
                    notifier.removeSuggestion(ignored);
                  },
                ),
              ).animate().fadeIn().slideY(begin: 0.1),
            ],
            if (!state.isLoading && state.error == null && state.suggestions.isEmpty && _controller.text.isNotEmpty)
               Padding(
                 padding: const EdgeInsets.only(top: 40),
                 child: Center(
                   child: Text(
                     "No specific improvements found by AI. Your draft looks solid!",
                     style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 12, fontStyle: FontStyle.italic),
                     textAlign: TextAlign.center,
                   ),
                 ),
               ),
          ],
        ),
      ),
    );
  }
}

