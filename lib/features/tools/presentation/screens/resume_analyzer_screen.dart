import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/colors.dart';
import '../providers/resume_provider.dart';

class ResumeAnalyzerScreen extends ConsumerStatefulWidget {
  const ResumeAnalyzerScreen({super.key});

  @override
  ConsumerState<ResumeAnalyzerScreen> createState() => _ResumeAnalyzerScreenState();
}

class _ResumeAnalyzerScreenState extends ConsumerState<ResumeAnalyzerScreen> {
  final _resumeController = TextEditingController();
  final _careerController = TextEditingController();

  @override
  void dispose() {
    _resumeController.dispose();
    _careerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(resumeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Resume Analyzer'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.result == null) ...[
              const Text(
                'Optimize your resume for your dream career.',
                style: TextStyle(fontSize: 16, color: AppColors.textSecondaryLight),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _careerController,
                decoration: InputDecoration(
                  labelText: 'Target Career (e.g., Software Engineer)',
                  prefixIcon: const Icon(Icons.work_outline),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _resumeController,
                maxLines: 8,
                decoration: InputDecoration(
                  labelText: 'Paste your resume text here...',
                  hintText: 'Work Experience, Skills, Education...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: state.isLoading 
                  ? null 
                  : () => ref.read(resumeProvider.notifier).analyzeResume(
                      _resumeController.text, 
                      _careerController.text,
                    ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: state.isLoading 
                  ? const CircularProgressIndicator(color: Colors.white) 
                  : const Text('Analyze Resume'),
              ),
            ] else ...[
              _buildResultCard(state.result!),
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: () => ref.read(resumeProvider.notifier).reset(),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Start New Analysis'),
              ),
            ],
            if (state.error != null) ...[
              const SizedBox(height: 16),
              Text(state.error!, style: const TextStyle(color: Colors.red)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(ResumeAnalysisResult result) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Match Score', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: result.score > 70 ? Colors.green.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${result.score}%',
                    style: TextStyle(
                      color: result.score > 70 ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: result.score / 100,
              backgroundColor: Colors.grey.shade200,
              color: result.score > 70 ? Colors.green : Colors.orange,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 24),
            const Text('Feedback', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(result.overallFeedback, style: const TextStyle(color: AppColors.textSecondaryLight)),
            const SizedBox(height: 24),
            if (result.missingKeywords.isNotEmpty) ...[
              const Text('Missing Keywords', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: result.missingKeywords.map((k) => Chip(
                  label: Text(k, style: const TextStyle(fontSize: 12)),
                  backgroundColor: Colors.grey.shade100,
                )).toList(),
              ),
              const SizedBox(height: 24),
            ],
            const Text('Suggestions', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...result.suggestions.map((s) => Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.lightbulb_outline, size: 16, color: Colors.amber),
                  const SizedBox(width: 8),
                  Expanded(child: Text(s, style: const TextStyle(fontSize: 14))),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }
}
