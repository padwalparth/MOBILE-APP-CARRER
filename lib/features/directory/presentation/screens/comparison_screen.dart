import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/colors.dart';
import '../../domain/entities/course_entity.dart';

class ComparisonScreen extends StatelessWidget {
  final List<CourseEntity> courses;

  const ComparisonScreen({super.key, required this.courses});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Compare Careers', style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.white),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabelsColumn(),
                  ...courses.map((course) => _buildCourseColumn(context, course)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabelsColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 120), // Height of the course header
        _buildLabelCell('DURATION'),
        _buildLabelCell('STREAM'),
        _buildLabelCell('ELIGIBILITY'),
        _buildLabelCell('AVG SALARY'),
        _buildLabelCell('DESCRIPTION'),
      ],
    );
  }

  Widget _buildCourseColumn(BuildContext context, CourseEntity course) {
    final width = MediaQuery.of(context).size.width * 0.45;
    return Container(
      width: width,
      margin: const EdgeInsets.only(left: 16),
      child: Column(
        children: [
          Container(
            height: 100,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.glassBorder),
            ),
            child: Center(
              child: Text(
                course.name,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _buildValueCell(course.duration, color: AppColors.primary),
          _buildValueCell(course.stream, isCaps: true),
          _buildValueCell(course.eligibility),
          _buildValueCell(course.averageSalary, color: AppColors.success),
          _buildValueCell(course.description, isSmall: true),
        ],
      ),
    );
  }

  Widget _buildLabelCell(String label) {
    return Container(
      height: 80,
      alignment: Alignment.centerLeft,
      child: Text(
        label,
        style: const TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1),
      ),
    );
  }

  Widget _buildValueCell(String value, {Color? color, bool isCaps = false, bool isSmall = false}) {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(vertical: 8),
      alignment: Alignment.center,
      child: Text(
        isCaps ? value.toUpperCase() : value,
        textAlign: TextAlign.center,
        maxLines: 4,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color ?? Colors.white70,
          fontWeight: FontWeight.w700,
          fontSize: isSmall ? 11 : 13,
        ),
      ),
    );
  }
}
