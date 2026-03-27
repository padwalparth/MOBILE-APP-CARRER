import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/colors.dart';
import '../providers/scholarship_provider.dart';

class ScholarshipScreen extends ConsumerStatefulWidget {
  const ScholarshipScreen({super.key});

  @override
  ConsumerState<ScholarshipScreen> createState() => _ScholarshipScreenState();
}

class _ScholarshipScreenState extends ConsumerState<ScholarshipScreen> {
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
      appBar: AppBar(
        title: const Text('Scholarship Scout 🎓'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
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
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Progress indicator
          LinearProgressIndicator(
            value: (state.step + 1) / _steps.length,
            backgroundColor: Colors.grey.withValues(alpha: 0.2),
            color: Colors.orangeAccent,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 32),
          Text(
            'Step ${state.step + 1} of ${_steps.length}',
            style: const TextStyle(color: AppColors.textSecondaryLight, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            currentStepData['label'],
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.orange),
          ),
          const SizedBox(height: 32),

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
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: state.isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : Text(state.step < _steps.length - 1 ? 'Next' : 'Find Scholarships',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 16),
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
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: currentValue.isEmpty ? null : currentValue,
          hint: Padding(
             padding: const EdgeInsets.symmetric(horizontal: 16),
             child: Text('Select ${stepData['label']}'),
          ),
          isExpanded: true,
          icon: const Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.keyboard_arrow_down),
          ),
          items: (stepData['options'] as List<String>)
              .map((o) => DropdownMenuItem(
                    value: o,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(o),
                    ),
                  ))
              .toList(),
          onChanged: (val) {
            if (val != null) {
              ref.read(scholarshipProvider.notifier).updateProfileField(key, val);
            }
          },
        ),
      ),
    );
  }

  Widget _buildTextField(ScholarshipState state, Map<String, dynamic> stepData) {
    final key = stepData['key'];
    String currentValue = '';
    
    switch (key) {
      case 'income': currentValue = state.income; break;
      case 'interests': currentValue = state.interests; break;
      case 'achievements': currentValue = state.achievements; break;
    }

    return TextField(
      key: ValueKey(key),
      controller: TextEditingController(text: currentValue)..selection = TextSelection.collapsed(offset: currentValue.length),
      keyboardType: stepData['type'] == 'number' ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        hintText: stepData['placeholder'] ?? stepData['label'],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Theme.of(context).cardTheme.color,
      ),
      onChanged: (val) => ref.read(scholarshipProvider.notifier).updateProfileField(key, val),
    );
  }

  Widget _buildResultsView(List<String> matches, String? error) {
    return Column(
      children: [
        if (error != null)
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.redAccent.withValues(alpha: 0.1),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: Colors.orange),
                const SizedBox(width: 8),
                Expanded(child: Text(error, style: const TextStyle(color: Colors.orange))),
              ],
            ),
          ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: matches.length,
            itemBuilder: (context, index) {
              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.orange.withValues(alpha: 0.3))),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: _parseMarkdown(matches[index]),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: OutlinedButton(
            onPressed: () => ref.read(scholarshipProvider.notifier).reset(),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              side: const BorderSide(color: Colors.orange),
            ),
            child: const Text('Start New Search', style: TextStyle(color: Colors.orange)),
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
      final boldRegex = RegExp(r'\*\*(.*?)\*\*');
      int lastIndex = 0;
      
      for (final match in boldRegex.allMatches(line)) {
        if (match.start > lastIndex) {
          spans.add(TextSpan(text: line.substring(lastIndex, match.start)));
        }
        spans.add(TextSpan(
          text: match.group(1),
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange),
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
        style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color, fontSize: 14, height: 1.5),
        children: spans,
      ),
    );
  }
}
