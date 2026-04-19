import 'package:flutter/material.dart';
import '../../../../core/theme/colors.dart';
import '../../domain/entities/exam_entity.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

class EligibilityCheckerScreen extends StatefulWidget {
  final EntranceExam exam;

  const EligibilityCheckerScreen({super.key, required this.exam});

  @override
  State<EligibilityCheckerScreen> createState() => _EligibilityCheckerScreenState();
}

class _EligibilityCheckerScreenState extends State<EligibilityCheckerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _marksController = TextEditingController();
  String? _selectedStream;
  List<String> _userStreams = ['Science', 'Commerce', 'Arts'];
  bool? _isEligible;
  String _resultMessage = "";

  @override
  void dispose() {
    _marksController.dispose();
    super.dispose();
  }

  void _checkEligibility() {
    if (!_formKey.currentState!.validate()) return;

    final double? userMarks = double.tryParse(_marksController.text);
    if (userMarks == null) return;

    bool eligible = true;
    String message = "Congratulations! You meet the minimum requirements for this exam.";

    // Check percentage
    if (widget.exam.minPercentage != null && userMarks < widget.exam.minPercentage!) {
      eligible = false;
      message = "Your percentage (${userMarks}%) is below the minimum required (${widget.exam.minPercentage}%).";
    }

    // Check stream (mock logic: Engineering/Medical usually require Science)
    if (eligible && (widget.exam.category == 'Engineering' || widget.exam.category == 'Medical')) {
      if (_selectedStream != 'Science') {
        eligible = false;
        message = "This exam usually requires a Science background.";
      }
    }

    setState(() {
      _isEligible = eligible;
      _resultMessage = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'ELIGIBILITY CHECKER',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 2, color: AppColors.primary),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Checking for ${widget.exam.name}',
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 32),
            
            if (_isEligible == null) 
              _buildForm()
            else 
              _buildResult(),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ENTER YOUR 12TH PERCENTAGE',
            style: TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _marksController,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'e.g. 85.5',
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.all(20),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Please enter your marks';
              final val = double.tryParse(value);
              if (val == null || val < 0 || val > 100) return 'Enter a valid percentage (0-100)';
              return null;
            },
          ),
          const SizedBox(height: 32),
          const Text(
            'SELECT YOUR STREAM',
            style: TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedStream,
                hint: Text('Select Stream', style: TextStyle(color: Colors.white.withOpacity(0.3))),
                dropdownColor: AppColors.surface,
                isExpanded: true,
                icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary),
                items: _userStreams.map((String stream) {
                  return DropdownMenuItem<String>(
                    value: stream,
                    child: Text(stream, style: const TextStyle(color: Colors.white)),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedStream = newValue;
                  });
                },
              ),
            ),
          ),
          const SizedBox(height: 48),
          ElevatedButton(
            onPressed: _selectedStream == null ? null : _checkEligibility,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              disabledBackgroundColor: Colors.white10,
            ),
            child: Ink(
              decoration: BoxDecoration(
                gradient: _selectedStream == null ? null : AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                height: 60,
                alignment: Alignment.center,
                child: const Text('RUN ELIGIBILITY CHECK', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1)),
              ),
            ),
          ).animate().fadeIn(delay: 500.ms),
        ],
      ),
    );
  }

  Widget _buildResult() {
    final bool eligible = _isEligible ?? false;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(32),
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: eligible ? Colors.green.withOpacity(0.3) : Colors.red.withOpacity(0.3)),
          ),
          child: Column(
            children: [
              Icon(
                eligible ? Icons.check_circle_rounded : Icons.cancel_rounded,
                color: eligible ? Colors.greenAccent : Colors.redAccent,
                size: 64,
              ),
              const SizedBox(height: 24),
              Text(
                eligible ? 'YOU ARE ELIGIBLE!' : 'NOT ELIGIBLE',
                style: TextStyle(
                  color: eligible ? Colors.greenAccent : Colors.redAccent,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _resultMessage,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14, height: 1.5),
              ),
            ],
          ),
        ).animate().scale(begin: const Offset(0.8, 0.8)),
        const SizedBox(height: 32),
        TextButton(
          onPressed: () => setState(() => _isEligible = null),
          child: const Text('RE-CHECK WITH DIFFERENT MARKS', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800)),
        ),
      ],
    );
  }
}
