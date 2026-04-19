import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/colors.dart';
import '../../domain/entities/inline_suggestion.dart';

class InlineSuggestionEditor extends StatefulWidget {
  final String text;
  final List<InlineSuggestion> suggestions;
  final Function(String newText, InlineSuggestion applied) onApply;
  final Function(InlineSuggestion ignored) onIgnore;

  const InlineSuggestionEditor({
    super.key,
    required this.text,
    required this.suggestions,
    required this.onApply,
    required this.onIgnore,
  });

  @override
  State<InlineSuggestionEditor> createState() => _InlineSuggestionEditorState();
}

class _InlineSuggestionEditorState extends State<InlineSuggestionEditor> {
  InlineSuggestion? _activeSuggestion;
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;

  @override
  void dispose() {
    _removeOverlay();
    super.dispose();
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    setState(() => _activeSuggestion = null);
  }

  void _showSuggestionOverlay(BuildContext context, InlineSuggestion suggestion) {
    _removeOverlay();
    setState(() => _activeSuggestion = suggestion);

    _overlayEntry = OverlayEntry(
      builder: (context) {
        return Positioned(
          width: MediaQuery.of(context).size.width - 48,
          child: CompositedTransformFollower(
            link: _layerLink,
            showWhenUnlinked: false,
            offset: const Offset(0, 32),
            child: Material(
              color: Colors.transparent,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.5),
                      blurRadius: 40,
                      offset: const Offset(0, 15),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.auto_awesome_rounded, color: AppColors.accent, size: 16),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'AI SUGGESTION',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: AppColors.accent,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Text(
                        suggestion.suggestedText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          height: 1.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      suggestion.reason,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 12,
                        height: 1.5,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () {
                            widget.onIgnore(suggestion);
                            _removeOverlay();
                          },
                          child: Text(
                            'IGNORE',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.4),
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: () {
                            final newText = widget.text.replaceFirst(
                              suggestion.originalText,
                              suggestion.suggestedText,
                            );
                            widget.onApply(newText, suggestion);
                            _removeOverlay();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.black,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          ),
                          child: const Text(
                            'APPLY REWRITE',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 11,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.05, duration: 300.ms),
            ),
          ),
        );
      },
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.suggestions.isEmpty) {
      return Text(
        widget.text,
        style: TextStyle(color: Colors.white.withValues(alpha: 0.9), height: 1.6, fontSize: 15),
      );
    }

    // Build rich text looking for occurrences
    List<TextSpan> spans = [];
    String remainingText = widget.text;

    // Track which suggestions we've placed
    final sortedSuggestions = List<InlineSuggestion>.from(widget.suggestions)
      ..sort((a, b) => b.originalText.length.compareTo(a.originalText.length));

    while (remainingText.isNotEmpty) {
      int firstMatchIndex = -1;
      InlineSuggestion? matchedSuggestion;

      for (var sug in sortedSuggestions) {
        if (!widget.suggestions.contains(sug)) continue; // might have been ignored/applied
        
        // Simple search
        final idx = remainingText.indexOf(sug.originalText);
        if (idx != -1 && (firstMatchIndex == -1 || idx < firstMatchIndex)) {
          firstMatchIndex = idx;
          matchedSuggestion = sug;
        }
      }

      if (firstMatchIndex == -1 || matchedSuggestion == null) {
        spans.add(TextSpan(text: remainingText));
        break;
      }

      if (firstMatchIndex > 0) {
        spans.add(TextSpan(text: remainingText.substring(0, firstMatchIndex)));
      }

      final isActive = _activeSuggestion == matchedSuggestion;
      spans.add(
        TextSpan(
          text: remainingText.substring(
              firstMatchIndex, firstMatchIndex + matchedSuggestion.originalText.length),
          style: TextStyle(
            backgroundColor: isActive 
                ? AppColors.primary.withValues(alpha: 0.4) 
                : AppColors.primary.withValues(alpha: 0.15),
            color: isActive ? Colors.white : AppColors.primary,
            fontWeight: FontWeight.w600,
            decoration: TextDecoration.underline,
            decorationColor: AppColors.primary.withValues(alpha: 0.5),
            decorationStyle: TextDecorationStyle.dotted,
          ),
          recognizer: TapGestureRecognizer()
            ..onTap = () {
              _showSuggestionOverlay(context, matchedSuggestion!);
            },
        ),
      );

      remainingText = remainingText.substring(firstMatchIndex + matchedSuggestion.originalText.length);
    }

    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _removeOverlay, // dismiss on tap outside
        child: RichText(
          text: TextSpan(
            style: TextStyle(color: Colors.white.withValues(alpha: 0.9), height: 1.6, fontSize: 15),
            children: spans,
          ),
        ),
      ),
    );
  }
}
