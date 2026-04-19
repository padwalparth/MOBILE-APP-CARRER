import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/colors.dart';
import '../providers/scholarship_provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

class ScholarshipScreen extends ConsumerStatefulWidget {
  const ScholarshipScreen({super.key});

  @override
  ConsumerState<ScholarshipScreen> createState() => _ScholarshipScreenState();
}

class _ScholarshipScreenState extends ConsumerState<ScholarshipScreen> {
  final _incomeController = TextEditingController();
  final _interestsController = TextEditingController();
  final _achievementsController = TextEditingController();

  @override
  void dispose() {
    _incomeController.dispose();
    _interestsController.dispose();
    _achievementsController.dispose();
    super.dispose();
  }

  final List<Map<String, dynamic>> _steps = [
    {
      'key': 'state',
      'label': 'State',
      'type': 'select',
      'options': ['West Bengal', 'Bihar', 'Maharashtra', 'Tamil Nadu', 'All']
    },
    {
      'key': 'board',
      'label': 'Board',
      'type': 'select',
      'options': ['CBSE', 'ICSE', 'State Board']
    },
    {
      'key': 'grade',
      'label': 'Grade',
      'type': 'select',
      'options': ['9', '10', '11', '12', 'College']
    },
    {
      'key': 'category',
      'label': 'Category',
      'type': 'select',
      'options': ['General', 'SC', 'ST', 'OBC', 'EWS', 'Minority', 'EBC']
    },
    {
      'key': 'income',
      'label': 'Family Income (₹ yearly)',
      'type': 'number',
    },
    {
      'key': 'interests',
      'label': 'Interests',
      'type': 'text',
      'placeholder': 'e.g. Science, Arts'
    },
    {
      'key': 'achievements',
      'label': 'Achievements',
      'type': 'text',
      'placeholder': 'Optional, e.g. Olympiad winner'
    },
  ];

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(scholarshipProvider);
    final currentStepData = _steps[state.step];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Scholarship Scout',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: Colors.white, letterSpacing: -0.5),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () {
            if (state.step > 0 && state.matches.isEmpty) {
              ref.read(scholarshipProvider.notifier).previousStep();
            } else {
              context.pop();
            }
          },
        ),
      ),
      body: SafeArea(
        child: state.matches.isNotEmpty
            ? _buildResultsView(state.matches, state.error)
            : _buildFormView(state, currentStepData),
      ),
    );
  }

  Widget _buildFormView(ScholarshipState state, Map<String, dynamic> currentStepData) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Progress indicator
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: (state.step + 1) / _steps.length,
              backgroundColor: Colors.white.withOpacity(0.05),
              color: AppColors.primary,
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 48),
          Text(
            'STEP ${state.step + 1} OF ${_steps.length}',
            style: const TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 2),
          ),
          const SizedBox(height: 12),
          Text(
            currentStepData['label'],
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -1),
          ),
          const SizedBox(height: 40),

          // Input field based on type
          if (currentStepData['type'] == 'select')
            _buildDropdown(state, currentStepData)
          else
            _buildTextField(state, currentStepData),

          const Spacer(),

          // Next / Search button
          ElevatedButton(
            onPressed: state.isLoading || !_isCurrentStepValid(state, currentStepData['key'])
                ? null
                : () => ref.read(scholarshipProvider.notifier).nextStep(_steps.length),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              elevation: 0,
            ),
            child: Opacity(
              opacity: (state.isLoading || !_isCurrentStepValid(state, currentStepData['key'])) ? 0.5 : 1.0,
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
                      : Text(
                          state.step < _steps.length - 1 ? 'CONTINUE' : 'FIND SCHOLARSHIPS',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1),
                        ),
                ),
              ),
            ),
          ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
        ],
      ),
    );
  }

  bool _isCurrentStepValid(ScholarshipState state, String key) {
    switch (key) {
      case 'state': return state.state.isNotEmpty;
      case 'board': return state.board.isNotEmpty;
      case 'grade': return state.grade.isNotEmpty;
      case 'category': return state.category.isNotEmpty;
      case 'income': return state.income.isNotEmpty && int.tryParse(state.income) != null;
      case 'interests': return state.interests.isNotEmpty;
      case 'achievements': return true; // Optional
      default: return false;
    }
  }

  Widget _buildDropdown(ScholarshipState state, Map<String, dynamic> stepData) {
    final key = stepData['key'];
    String currentValue = '';
    
    switch (key) {
      case 'state': currentValue = state.state; break;
      case 'board': currentValue = state.board; break;
      case 'grade': currentValue = state.grade; break;
      case 'category': currentValue = state.category; break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: currentValue.isEmpty ? null : currentValue,
          dropdownColor: AppColors.surface,
          hint: Text('Select ${stepData['label']}', style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 15)),
          isExpanded: true,
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
          icon: const Icon(Icons.expand_more_rounded, color: AppColors.primary),
          items: (stepData['options'] as List<String>)
              .map((o) => DropdownMenuItem(
                    value: o,
                    child: Text(o),
                  ))
              .toList(),
          onChanged: (val) {
            if (val != null) {
              ref.read(scholarshipProvider.notifier).updateProfileField(key, val);
            }
          },
        ),
      ),
    ).animate().fadeIn().slideX(begin: 0.1);
  }

  Widget _buildTextField(ScholarshipState state, Map<String, dynamic> stepData) {
    final key = stepData['key'];
    TextEditingController controller;
    
    switch (key) {
      case 'income': controller = _incomeController; break;
      case 'interests': controller = _interestsController; break;
      case 'achievements': controller = _achievementsController; break;
      default: controller = TextEditingController(); // Should not happen
    }

    // Sync state to controller initially if needed (rare for this flow but safe)
    if (controller.text != _getValueFromState(state, key)) {
      controller.text = _getValueFromState(state, key);
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: TextField(
        key: ValueKey(key),
        controller: controller,
        keyboardType: stepData['type'] == 'number' ? TextInputType.number : TextInputType.text,
        style: TextStyle(
          color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black, 
          fontSize: 16, 
          fontWeight: FontWeight.w600
        ),
        cursorColor: AppColors.primary,
        decoration: InputDecoration(
          hintText: stepData['placeholder'] ?? stepData['label'],
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 15),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(20),
        ),
        onChanged: (val) => ref.read(scholarshipProvider.notifier).updateProfileField(key, val),
      ),
    ).animate().fadeIn().slideX(begin: 0.1);
  }

  String _getValueFromState(ScholarshipState state, String key) {
    switch (key) {
      case 'income': return state.income;
      case 'interests': return state.interests;
      case 'achievements': return state.achievements;
      default: return '';
    }
  }

  Widget _buildResultsView(List<String> matches, String? error) {
    return Column(
      children: [
        if (error != null)
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.error.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.error.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 20),
                const SizedBox(width: 12),
                Expanded(child: Text(error, style: const TextStyle(color: AppColors.error, fontSize: 13, fontWeight: FontWeight.w600))),
              ],
            ),
          ).animate().fadeIn(),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(24),
            physics: const BouncingScrollPhysics(),
            itemCount: matches.length,
            itemBuilder: (context, index) {
              return Container(
                margin: const EdgeInsets.only(bottom: 20),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.glassBorder),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: _parseMarkdown(matches[index]),
              ).animate().fadeIn(delay: (index * 100).ms).slideY(begin: 0.1);
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(24.0),
          child: OutlinedButton(
            onPressed: () => ref.read(scholarshipProvider.notifier).reset(),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              side: BorderSide(color: AppColors.primary.withOpacity(0.5)),
            ),
            child: const Text('START NEW SEARCH', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 1)),
          ),
        ),
      ],
    );
  }

  // Simple basic markdown parser for displaying AI results
  Widget _parseMarkdown(String text) {
    final spans = <InlineSpan>[];
    
    // Split by newlines first
    final lines = text.split('\n');
    
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (line.trim().isEmpty) {
        spans.add(const TextSpan(text: '\n\n'));
        continue;
      }
      
      // Simple bold parsing **text**
      final boldRegex = RegExp(r'(?:\*\*|__)(.+?)(?:\*\*|__)');
      int lastIndex = 0;
      
      for (final match in boldRegex.allMatches(line)) {
        if (match.start > lastIndex) {
          spans.add(TextSpan(text: line.substring(lastIndex, match.start)));
        }
        spans.add(TextSpan(
          text: match.group(1),
          style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.secondary, fontSize: 15),
        ));
        lastIndex = match.end;
      }
      
      if (lastIndex < line.length) {
        spans.add(TextSpan(text: line.substring(lastIndex)));
      }
      
      if (i < lines.length - 1) spans.add(const TextSpan(text: '\n'));
    }

    return RichText(
      text: TextSpan(
        style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14, height: 1.6, fontWeight: FontWeight.w500),
        children: spans,
      ),
    );
  }
}
