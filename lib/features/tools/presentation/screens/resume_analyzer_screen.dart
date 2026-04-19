import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/colors.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../providers/resume_provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../widgets/inline_suggestion_editor.dart';
import '../../domain/entities/inline_suggestion.dart';
import '../../domain/entities/document_version.dart';
import '../widgets/version_history_drawer.dart';
import '../widgets/template_selector_sheet.dart';
import '../../data/repositories/tools_repository_provider.dart';

class ResumeAnalyzerScreen extends ConsumerStatefulWidget {
  const ResumeAnalyzerScreen({super.key});

  @override
  ConsumerState<ResumeAnalyzerScreen> createState() => _ResumeAnalyzerScreenState();
}

class _ResumeAnalyzerScreenState extends ConsumerState<ResumeAnalyzerScreen> {
  final _resumeController = TextEditingController();
  final _careerController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  List<DocumentVersion> _history = [];
  bool _isLoadingHistory = false;

  @override
  void dispose() {
    _resumeController.dispose();
    _careerController.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    
    setState(() => _isLoadingHistory = true);
    try {
      final repo = ref.read(toolsFirestoreRepositoryProvider);
      final history = await repo.getHistory(user.uid, 'resume');
      setState(() {
        _history = history;
        _isLoadingHistory = false;
      });
      _scaffoldKey.currentState?.openEndDrawer();
    } catch (e) {
      setState(() => _isLoadingHistory = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(resumeProvider);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      endDrawer: VersionHistoryDrawer(
        versions: _history,
        onRestore: (version) {
          setState(() {
            _resumeController.text = version.content;
          });
          ref.read(resumeProvider.notifier).reset();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Restored previous draft.', style: TextStyle(fontWeight: FontWeight.w700)),
              backgroundColor: AppColors.primary,
            ),
          );
        },
      ),
      appBar: AppBar(
        title: const Text(
          'AI Resume Analyzer',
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
          _isLoadingHistory 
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
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.result == null) ...[
              const Text(
                'Optimize your professional narrative for your target career.',
                style: TextStyle(fontSize: 15, color: Colors.white54, height: 1.5),
                textAlign: TextAlign.center,
              ).animate().fadeIn().slideY(begin: -0.2),
              const SizedBox(height: 40),
              _buildSectionTitle('TARGET CAREER'),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _careerController,
                hintText: 'e.g. Senior Software Engineer',
                icon: Icons.work_rounded,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSectionTitle('RESUME CONTENT'),
                  GestureDetector(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) => TemplateSelectorSheet(
                          category: 'resumes',
                          onSelect: (content) {
                            setState(() {
                              _resumeController.text = content;
                            });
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
              const SizedBox(height: 12),
              _buildTextField(
                controller: _resumeController,
                hintText: 'Paste your experience, skills, and education here...',
                maxLines: 10,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: state.isLoading 
                  ? null 
                  : () => ref.read(resumeProvider.notifier).analyzeResume(
                      _resumeController.text, 
                      _careerController.text,
                    ),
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
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3)) 
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.analytics_rounded, color: Colors.white, size: 20),
                            SizedBox(width: 12),
                            Text('ANALYZE NOW', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14, letterSpacing: 1)),
                          ],
                        ),
                  ),
                ),
              ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),
            ] else ...[
              _buildResultCard(state.result!),
              const SizedBox(height: 32),
              OutlinedButton(
                onPressed: () => ref.read(resumeProvider.notifier).reset(),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  side: BorderSide(color: AppColors.primary.withOpacity(0.5)),
                ),
                child: const Text('START NEW ANALYSIS', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1)),
              ).animate().fadeIn(delay: 600.ms),
            ],
            if (state.error != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.error.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
                child: Text(state.error!, style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.w600, fontSize: 13)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: AppColors.primary, letterSpacing: 2),
    );
  }

  Widget _buildTextField({required TextEditingController controller, required String hintText, IconData? icon, int maxLines = 1}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: TextStyle(
          color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black, 
          fontSize: 15, 
          fontWeight: FontWeight.w500
        ),
        cursorColor: AppColors.primary,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 14),
          prefixIcon: icon != null ? Icon(icon, color: AppColors.primary, size: 20) : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(20),
        ),
      ),
    ).animate().fadeIn().slideX(begin: 0.05);
  }

  Widget _buildResultCard(ResumeAnalysisResult result) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('ANALYSIS COMPLETE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: AppColors.primary, letterSpacing: 1.5)),
                      const SizedBox(height: 4),
                      Text(
                        'Match Score: ${result.score}%',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20),
                      ),
                    ],
                  ),
                  _buildCircularScore(result.score),
                ],
              ),
              if (result.isMismatch) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.error.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 20),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'CAREER MISMATCH DETECTED',
                          style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1),
                        ),
                      ),
                    ],
                  ),
                ).animate().shake(),
              ],
              const SizedBox(height: 24),
              const Divider(color: Colors.white10),
              const SizedBox(height: 24),
              Text(
                result.overallFeedback,
                style: TextStyle(color: Colors.white.withValues(alpha: 0.7), height: 1.6, fontSize: 14, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ).animate().fadeIn().slideY(begin: 0.1),
        const SizedBox(height: 32),
        const Text(
          'INTERACTIVE REVIEW',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: AppColors.primary, letterSpacing: 2),
        ).animate().fadeIn(delay: 200.ms),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.glassBorder),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 40, offset: const Offset(0, 20)),
            ],
          ),
          child: InlineSuggestionEditor(
            text: _resumeController.text,
            suggestions: result.inlineSuggestions,
            onApply: (newText, applied) {
              setState(() {
                _resumeController.text = newText;
              });
              ref.read(resumeProvider.notifier).removeSuggestion(applied);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Suggestion Applied!', style: TextStyle(fontWeight: FontWeight.w700)),
                  backgroundColor: AppColors.success,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            onIgnore: (ignored) {
              ref.read(resumeProvider.notifier).removeSuggestion(ignored);
            },
          ),
        ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.05),
        if (result.missingKeywords.isNotEmpty) ...[
          const SizedBox(height: 32),
          const Text(
            'MISSING KEYWORDS',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: AppColors.accent, letterSpacing: 2),
          ).animate().fadeIn(delay: 400.ms),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 10,
            children: result.missingKeywords.map((k) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: Text(k, style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600)),
            )).toList(),
          ).animate().fadeIn(delay: 500.ms),
        ],
      ],
    );
  }

  Widget _buildCircularScore(int score) {
    return SizedBox(
      height: 60,
      width: 60,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: score / 100,
            strokeWidth: 6,
            backgroundColor: Colors.white.withValues(alpha: 0.1),
            color: score > 70 ? AppColors.success : AppColors.accent,
          ),
          Center(
            child: Text(
              '${score}%',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
