import 'package:flutter/material.dart';
import '../core/constants/platform_constants.dart';
import '../core/theme/grio_colors.dart';
import '../models/platform_config.dart';

/// Category filter pills matching src/components/studio/CategoryFilter.tsx
/// (All, Video, Communities, Micro, Launch).
class CategoryFilterBar extends StatelessWidget {
  const CategoryFilterBar({
    super.key,
    required this.activeCategory,
    required this.onSelectCategory,
    this.counts,
  });

  final PlatformCategory activeCategory;
  final ValueChanged<PlatformCategory> onSelectCategory;
  final Map<PlatformCategory, int>? counts;

  @override
  Widget build(BuildContext context) {
    final grio = context.grio;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: PlatformConstants.categories.map((cat) {
          final isActive = activeCategory == cat.id;
          final count = counts?[cat.id];

          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: InkWell(
              onTap: () => onSelectCategory(cat.id),
              borderRadius: BorderRadius.circular(999),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: isActive
                      ? grio.accentBlueSubtle
                      : grio.elevated.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: isActive
                        ? grio.accentBlue.withValues(alpha: 0.5)
                        : grio.borderSubtle,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      cat.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            isActive ? FontWeight.w600 : FontWeight.w500,
                        color: isActive ? grio.accentBlue : grio.textSecondary,
                      ),
                    ),
                    if (count != null) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: isActive ? grio.accentBlue : grio.surface,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$count',
                          style: TextStyle(
                            fontSize: 10,
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w600,
                            color: isActive ? Colors.white : grio.textTertiary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
