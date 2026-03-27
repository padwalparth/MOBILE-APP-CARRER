import 'package:flutter/material.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/services/open_router_service.dart';

class SopAssistantScreen extends StatefulWidget {
  const SopAssistantScreen({super.key});

  @override
  State<SopAssistantScreen> createState() => _SopAssistantScreenState();
}

class _SopAssistantScreenState extends State<SopAssistantScreen> {
  final TextEditingController _controller = TextEditingController();
  final OpenRouterService _aiService = OpenRouterService();
  String _result = '';
  bool _isLoading = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _optimizeSop() async {
    if (_controller.text.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _result = '';
    });

    final prompt = """
You are an expert Admissions Consultant for top global universities.
The user will provide their draft Statement of Purpose (SOP).
Your task:
1. Rewrite the SOP to be more professional, compelling, and impactful.
2. Focus on clear storytelling and strong academic/professional motivations.
3. Keep it within a reasonable length for a standard SOP.
4. Provide the rewritten version first, then a few bullet points explaining the major improvements.

DRAFT SOP:
${_controller.text}
""";

    try {
      final messages = [
        {'role': 'system', 'content': 'You are a professional admissions consultant.'},
        {'role': 'user', 'content': prompt},
      ];

      final optimized = await _aiService.getChatCompletion(messages);
      setState(() {
        _result = optimized;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _result = "Error: ${e.toString()}";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI SOP Assistant'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.secondary],
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Paste your Statement of Purpose (SOP) draft below:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              maxLines: 10,
              decoration: InputDecoration(
                hintText: 'My interest in computer science began when...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.grey.withValues(alpha: 0.05),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _optimizeSop,
              icon: _isLoading 
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) 
                  : const Icon(Icons.auto_awesome),
              label: Text(_isLoading ? 'Optimizing...' : 'Optimize with AI'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            if (_result.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text(
                'AI Optimized Version:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
                ),
                child: SelectableText(
                  _result,
                  style: const TextStyle(height: 1.5),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
