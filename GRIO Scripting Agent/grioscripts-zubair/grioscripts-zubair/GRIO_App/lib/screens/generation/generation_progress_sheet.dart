import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/platform_constants.dart';
import '../../core/theme/grio_colors.dart';
import '../../models/campaign_model.dart';
import '../../providers/studio_provider.dart';

/// Live AI Generation Progress Bottom Sheet showing real SSE status per platform.
class GenerationProgressSheet extends ConsumerWidget {
  const GenerationProgressSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final grio = context.grio;
    final studio = ref.watch(studioProvider);
    final total = studio.orderedPlatformIds.length;
    final done = studio.readyCardsCount + studio.errorCardsCount;
    final progress = total > 0 ? done / total : 0.0;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.65,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: grio.borderHover,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        studio.isGenerating
                            ? 'Streaming 14-Platform Pipeline'
                            : 'Generation Pipeline Summary',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: grio.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${studio.readyCardsCount} ready • ${studio.errorCardsCount} failed • $total total',
                        style: TextStyle(
                          fontSize: 12,
                          color: grio.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  if (studio.isGenerating)
                    OutlinedButton.icon(
                      onPressed: () {
                        ref.read(studioProvider.notifier).cancelGeneration();
                      },
                      icon: const Icon(
                        Icons.stop_circle_outlined,
                        size: 16,
                        color: GrioColors.statusDanger,
                      ),
                      label: const Text('Cancel'),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: studio.isGenerating ? progress : 1.0,
                  minHeight: 6,
                  backgroundColor: grio.surface,
                  color: grio.accentBlue,
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: ListView.separated(
                  controller: scrollController,
                  itemCount: studio.orderedPlatformIds.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, idx) {
                    final id = studio.orderedPlatformIds[idx];
                    final card = studio.cards[id];
                    final cfg = PlatformConstants.configs[id]!;
                    final status = card?.status ?? CardLifecycleStatus.skeleton;

                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: grio.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: grio.borderSubtle),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: cfg.brandColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  cfg.name,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: grio.textPrimary,
                                  ),
                                ),
                                Text(
                                  status == CardLifecycleStatus.ready
                                      ? '${card!.charCount} chars • ${card.auditStatus.apiValue}'
                                      : status == CardLifecycleStatus.error
                                          ? (card?.error ?? 'Failed')
                                          : 'Running 3-stage anti-slop pipeline...',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: status == CardLifecycleStatus.error
                                        ? GrioColors.statusDanger
                                        : grio.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (status == CardLifecycleStatus.skeleton)
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: grio.accentBlue,
                              ),
                            )
                          else if (status == CardLifecycleStatus.ready)
                            const Icon(
                              Icons.check_circle_rounded,
                              size: 18,
                              color: GrioColors.statusSuccess,
                            )
                          else
                            IconButton(
                              tooltip: 'Retry',
                              visualDensity: VisualDensity.compact,
                              onPressed: () => ref
                                  .read(studioProvider.notifier)
                                  .retryPlatform(id),
                              icon: const Icon(
                                Icons.refresh_rounded,
                                size: 18,
                                color: GrioColors.statusDanger,
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
