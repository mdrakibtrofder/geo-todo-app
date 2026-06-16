import 'dart:io';

import 'package:flutter/material.dart';

import '../models/activity.dart';
import '../models/activity_category.dart' show ActivityCategoryX;
import '../utils/date_formatter.dart';

class ActivityCard extends StatelessWidget {
  const ActivityCard({
    super.key,
    required this.activity,
    required this.onTap,
    required this.onToggleComplete,
    required this.onToggleFavorite,
  });

  final Activity activity;
  final VoidCallback onTap;
  final VoidCallback onToggleComplete;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final cat = activity.category;
    final paths = activity.imagePaths;
    final genUrl = activity.generatedImageUrl;
    final hasImage = (paths != null && paths.isNotEmpty) || (genUrl != null);
    final imagePath = (paths != null && paths.isNotEmpty)
        ? paths.first
        : genUrl;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: cat.color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(cat.icon, color: cat.color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            activity.title.isEmpty
                                ? '(Untitled)'
                                : activity.title,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  decoration: activity.isCompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            activity.isFavorite
                                ? Icons.star
                                : Icons.star_border,
                            color: activity.isFavorite ? Colors.amber : null,
                            size: 20,
                          ),
                          onPressed: onToggleFavorite,
                          visualDensity: VisualDensity.compact,
                        ),
                        Checkbox(
                          value: activity.isCompleted,
                          onChanged: (_) => onToggleComplete(),
                        ),
                      ],
                    ),
                    if (activity.description.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        activity.description,
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _metaChip(context, cat.label, cat.color),
                        if (activity.hasLocation)
                          _metaChip(
                            context,
                            activity.location!.shortLabel,
                            scheme.tertiary,
                            icon: Icons.place_outlined,
                          ),
                        _metaChip(
                          context,
                          DateFormatter.relative(activity.createdAt),
                          scheme.onSurfaceVariant,
                          icon: Icons.schedule,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (imagePath != null &&
                  !imagePath.startsWith('http') &&
                  !imagePath.startsWith('data:')) ...[
                const SizedBox(width: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(imagePath),
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _metaChip(BuildContext context, String text, Color color,
      {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}
