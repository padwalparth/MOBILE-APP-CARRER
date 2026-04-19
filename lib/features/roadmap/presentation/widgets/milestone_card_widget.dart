import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/colors.dart';
import '../../domain/entities/milestone.dart';
import 'resource_links_section.dart';

class MilestoneCardWidget extends StatefulWidget {
  final Milestone milestone;
  final String effectiveStatus;
  final double effectiveProgress;
  final bool isLast;
  final int index;
  final VoidCallback onToggleComplete;
  final ValueChanged<double> onProgressChanged;

  const MilestoneCardWidget({
    super.key,
    required this.milestone,
    required this.effectiveStatus,
    required this.effectiveProgress,
    required this.isLast,
    required this.index,
    required this.onToggleComplete,
    required this.onProgressChanged,
  });

  @override
  State<MilestoneCardWidget> createState() => _MilestoneCardWidgetState();
}

class _MilestoneCardWidgetState extends State<MilestoneCardWidget>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;
  late AnimationController _checkController;
  late Animation<double> _checkScale;

  @override
  void initState() {
    super.initState();
    _checkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _checkScale = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _checkController, curve: Curves.elasticOut),
    );
    if (widget.effectiveStatus == 'completed') {
      _checkController.value = 0.0;
    }
  }

  @override
  void dispose() {
    _checkController.dispose();
    super.dispose();
  }

  Color get _statusColor {
    switch (widget.effectiveStatus) {
      case 'completed':
        return AppColors.success;
      case 'in-progress':
        return AppColors.primary;
      default:
        return Colors.white24;
    }
  }

  IconData get _statusIcon {
    switch (widget.effectiveStatus) {
      case 'completed':
        return Icons.check_circle_rounded;
      case 'in-progress':
        return Icons.stars_rounded;
      default:
        return Icons.radio_button_unchecked_rounded;
    }
  }

  void _handleToggle() {
    HapticFeedback.mediumImpact();
    _checkController.forward(from: 0.0);
    widget.onToggleComplete();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.milestone;
    final isCompleted = widget.effectiveStatus == 'completed';
    final isInProgress = widget.effectiveStatus == 'in-progress';
    final isLocked = widget.effectiveStatus == 'locked';

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─── Timeline column ────────────────────────
          Column(
            children: [
              GestureDetector(
                onTap: _handleToggle,
                behavior: HitTestBehavior.opaque,
                child: ScaleTransition(
                  scale: _checkScale,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: _statusColor.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(_statusIcon, color: _statusColor, size: 22),
                  ),
                ),
              ),
              if (!widget.isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [_statusColor.withValues(alpha: 0.5), Colors.white10],
                      ),
                    ),
                    margin: const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 20),

          // ─── Content card ───────────────────────────
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 28.0),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? AppColors.success.withValues(alpha: 0.05)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: isInProgress
                          ? AppColors.primary.withValues(alpha: 0.3)
                          : isCompleted
                              ? AppColors.success.withValues(alpha: 0.2)
                              : AppColors.glassBorder,
                    ),
                    boxShadow: [
                      if (isInProgress)
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () => setState(() => _expanded = !_expanded),
                        behavior: HitTestBehavior.opaque,
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.title,
                                style: TextStyle(
                                  color: isLocked ? Colors.white38 : Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
                                  decoration: isCompleted ? TextDecoration.lineThrough : null,
                                  decorationColor: AppColors.success.withValues(alpha: 0.5),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Separate Gesture Detector for Checkbox to ensure priority
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: _handleToggle,
                          behavior: HitTestBehavior.opaque,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0), // Increase hit target
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: isCompleted
                                    ? AppColors.success
                                    : Colors.white.withValues(alpha: 0.06),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isCompleted
                                      ? AppColors.success
                                      : Colors.white24,
                                  width: 2,
                                ),
                              ),
                              child: isCompleted
                                  ? const Icon(Icons.check_rounded, size: 18, color: Colors.black)
                                  : null,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Description
                      Text(
                        item.description,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.55),
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),

                      // Progress slider for in-progress items
                      if (isInProgress) ...[
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: SliderTheme(
                                data: SliderThemeData(
                                  activeTrackColor: AppColors.primary,
                                  inactiveTrackColor: Colors.white10,
                                  thumbColor: AppColors.primary,
                                  overlayColor: AppColors.primary.withValues(alpha: 0.15),
                                  trackHeight: 4,
                                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                                ),
                                child: Slider(
                                  value: widget.effectiveProgress,
                                  onChanged: (v) => widget.onProgressChanged(v),
                                  onChangeEnd: (v) {
                                    HapticFeedback.selectionClick();
                                    widget.onProgressChanged(v);
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${(widget.effectiveProgress * 100).toInt()}%',
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ],

                      // Skills chips
                      if (item.requiredSkills.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: item.requiredSkills.map((skill) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.white10),
                            ),
                            child: Text(
                              skill,
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.white60,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                              ),
                            ),
                          )).toList(),
                        ),
                      ],

                      // Expandable resource links
                      if (item.resourceLinks.isNotEmpty) ...[
                        AnimatedCrossFade(
                          firstChild: const SizedBox.shrink(),
                          secondChild: ResourceLinksSection(resources: item.resourceLinks),
                          crossFadeState: _expanded
                              ? CrossFadeState.showSecond
                              : CrossFadeState.showFirst,
                          duration: const Duration(milliseconds: 250),
                        ),
                        const SizedBox(height: 8),
                        Center(
                          child: Icon(
                            _expanded
                                ? Icons.keyboard_arrow_up_rounded
                                : Icons.keyboard_arrow_down_rounded,
                            color: Colors.white24,
                            size: 20,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ).animate().fadeIn(delay: (widget.index * 80).ms, duration: 350.ms).slideX(begin: 0.08);
  }
}
