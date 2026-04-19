import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/colors.dart';
import '../../domain/entities/resource_link.dart';

class ResourceLinksSection extends StatelessWidget {
  final List<ResourceLink> resources;

  const ResourceLinksSection({super.key, required this.resources});

  IconData _iconForType(ResourceType type) {
    switch (type) {
      case ResourceType.book:
        return Icons.menu_book_rounded;
      case ResourceType.video:
        return Icons.play_circle_rounded;
      case ResourceType.website:
        return Icons.language_rounded;
      case ResourceType.course:
        return Icons.school_rounded;
    }
  }

  Color _colorForType(ResourceType type) {
    switch (type) {
      case ResourceType.book:
        return const Color(0xFFFF9F43);
      case ResourceType.video:
        return const Color(0xFFFF6B6B);
      case ResourceType.website:
        return AppColors.accent;
      case ResourceType.course:
        return AppColors.primary;
    }
  }

  Future<void> _openLink(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (resources.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Row(
          children: [
            Icon(Icons.link_rounded, size: 14, color: Colors.white.withValues(alpha: 0.4)),
            const SizedBox(width: 6),
            Text(
              'RESOURCES',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: resources.map((r) {
            final color = _colorForType(r.type);
            return InkWell(
              onTap: () => _openLink(r.url),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: color.withValues(alpha: 0.2)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_iconForType(r.type), size: 13, color: color),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        r.title,
                        style: TextStyle(
                          fontSize: 10,
                          color: color,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
