import 'package:flutter/material.dart';
import '../core/constants/platform_constants.dart';
import '../core/theme/grio_colors.dart';
import '../models/platform_config.dart';

/// Multi-select grid of all 14 brand-colored platform chips matching PlatformChips.tsx.
class PlatformChipsGrid extends StatelessWidget {
  const PlatformChipsGrid({
    super.key,
    required this.selectedPlatforms,
    required this.activeCategory,
    required this.onTogglePlatform,
    required this.onSelectAllVisible,
    required this.onDeselectAllVisible,
  });

  final List<PlatformId> selectedPlatforms;
  final PlatformCategory activeCategory;
  final ValueChanged<PlatformId> onTogglePlatform;
  final ValueChanged<List<PlatformId>> onSelectAllVisible;
  final ValueChanged<List<PlatformId>> onDeselectAllVisible;

  @override
  Widget build(BuildContext context) {
    final grio = context.grio;
    final visible = activeCategory == PlatformCategory.all
        ? PlatformConstants.allPlatformIds
        : PlatformConstants.allPlatformIds
            .where(
              (id) => PlatformConstants.configs[id]?.category == activeCategory,
            )
            .toList();

    final allVisibleSelected =
        visible.isNotEmpty && visible.every(selectedPlatforms.contains);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: RichText(
                overflow: TextOverflow.ellipsis,
                text: TextSpan(
                  style: TextStyle(fontSize: 12, color: grio.textSecondary),
                  children: [
                    TextSpan(
                      text: '${selectedPlatforms.length}',
                      style: TextStyle(
                        color: grio.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextSpan(
                      text:
                          ' of ${PlatformConstants.allPlatformIds.length} Platforms Active',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            TextButton.icon(
              onPressed: () {
                if (allVisibleSelected) {
                  onDeselectAllVisible(visible);
                } else {
                  onSelectAllVisible(visible);
                }
              },
              style: TextButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: Icon(
                allVisibleSelected
                    ? Icons.check_box_outline_blank_rounded
                    : Icons.check_box_outlined,
                size: 15,
                color: allVisibleSelected ? grio.textSecondary : grio.accentBlue,
              ),
              label: Text(
                allVisibleSelected ? 'Deselect' : 'Select All',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color:
                      allVisibleSelected ? grio.textSecondary : grio.accentBlue,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: visible.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            mainAxisExtent: 46,
          ),
          itemBuilder: (context, index) {
            final id = visible[index];
            final cfg = PlatformConstants.configs[id]!;
            final isSelected = selectedPlatforms.contains(id);

            return InkWell(
              onTap: () => onTogglePlatform(id),
              borderRadius: BorderRadius.circular(8),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? grio.elevated
                      : grio.surface.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected ? grio.borderHover : grio.borderSubtle,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: GrioColors.adaptiveBrandColor(
                          cfg.brandColor,
                          Theme.of(context).brightness,
                        ),
                        shape: BoxShape.circle,
                        border: cfg.brandColor.toARGB32() == 0xFFFFFFFF
                            ? Border.all(color: grio.borderHover, width: 0.5)
                            : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        cfg.name,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w400,
                          color: isSelected
                              ? grio.textPrimary
                              : grio.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: isSelected ? grio.accentBlue : grio.surface,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color:
                              isSelected ? grio.accentBlue : grio.borderSubtle,
                        ),
                      ),
                      child: isSelected
                          ? const Icon(
                              Icons.check_rounded,
                              size: 13,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
