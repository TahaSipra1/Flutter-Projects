import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/api_constants.dart';
import '../../core/constants/platform_constants.dart';
import '../../core/theme/grio_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/campaign_model.dart';
import '../../providers/history_provider.dart';
import '../../providers/studio_provider.dart';
import '../../routing/app_router.dart';
import '../../widgets/grio_app_bar.dart';
import '../../widgets/inline_notice_banner.dart';
import '../../widgets/responsive_container.dart';

/// Campaign History screen preserving all functionality from src/app/history/page.tsx:
/// Search by topic/audience, filter by platform chips, skeleton loaders, empty states,
/// inline delete confirmation, "Open in Studio", and navigation to Campaign Details.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _deleteConfirmId;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(historyProvider.notifier).fetchCampaigns();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final grio = context.grio;
    final history = ref.watch(historyProvider);
    final notifier = ref.read(historyProvider.notifier);
    final filtered = notifier.filteredCampaigns;

    return Scaffold(
      backgroundColor: grio.canvas,
      appBar: const GrioAppBar(subtitleTag: 'v1.0 HISTORY'),
      body: ResponsiveConstrainedBody(
        child: RefreshIndicator(
          onRefresh: notifier.fetchCampaigns,
          color: grio.accentBlue,
          child: ListView(
            padding: const EdgeInsets.all(16),
          children: [
            // Title & Create CTA
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Campaign Library',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color: grio.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Inspect historical distribution campaigns, copy scripts, or reload into Studio.',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: grio.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: () => context.go(AppRoutes.studio),
                  icon: const Icon(Icons.bolt_rounded, size: 17),
                  label: const Text('New'),
                ),
              ],
            ),

            if (history.noticeMessage != null) ...[
              const SizedBox(height: 12),
              InlineNoticeBanner(
                message: history.noticeMessage!,
                tone: NoticeTone.info,
              ),
            ],
            if (history.error != null) ...[
              const SizedBox(height: 12),
              InlineNoticeBanner(
                message: history.error!,
                tone: NoticeTone.danger,
              ),
            ],

            const SizedBox(height: 14),

            // Search & Platform Filter Toolbar
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: grio.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: grio.borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _searchController,
                    style: TextStyle(fontSize: 13, color: grio.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Search campaigns by topic or audience...',
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        size: 18,
                        color: grio.textSecondary,
                      ),
                      suffixIcon: history.searchQuery.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                notifier.setSearchQuery('');
                              },
                              icon: Icon(
                                Icons.close_rounded,
                                size: 17,
                                color: grio.textSecondary,
                              ),
                            )
                          : null,
                    ),
                    onChanged: notifier.setSearchQuery,
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterChip(
                          label: 'All (${history.campaigns.length})',
                          selected: history.selectedPlatformFilter == 'all',
                          onTap: () => notifier.setPlatformFilter('all'),
                        ),
                        ...history.availablePlatforms.map((plat) {
                          final cfg = PlatformConstants.configForApiKey(plat);
                          return Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: _FilterChip(
                              label: cfg?.name ?? plat,
                              dotColor: cfg != null
                                  ? GrioColors.adaptiveBrandColor(
                                      cfg.brandColor,
                                      Theme.of(context).brightness,
                                    )
                                  : grio.accentBlue,
                              selected: history.selectedPlatformFilter == plat,
                              onTap: () => notifier.setPlatformFilter(plat),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Showing ${filtered.length} of ${history.campaigns.length}',
                    style: TextStyle(
                      fontSize: 11,
                      fontFamily: 'monospace',
                      color: grio.textTertiary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Body States
            if (history.isLoading && history.campaigns.isEmpty)
              ...List.generate(
                3,
                (_) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    height: 150,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: grio.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: grio.borderSubtle),
                    ),
                    child: Center(
                      child: CircularProgressIndicator(color: grio.accentBlue),
                    ),
                  ),
                ),
              )
            else if (history.error != null && history.campaigns.isEmpty)
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: grio.surface.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: GrioColors.statusDanger.withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      size: 40,
                      color: GrioColors.statusDanger,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Unable to Reach Archive',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: grio.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      history.error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: grio.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: notifier.fetchCampaigns,
                      icon: const Icon(Icons.refresh_rounded, size: 17),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              )
            else if (history.campaigns.isEmpty)
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: grio.surface.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: grio.borderSubtle),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.folder_outlined,
                      size: 40,
                      color: grio.accentBlue,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No Campaigns Saved Yet',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: grio.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Run your first multi-platform generation in the Studio workspace. Every campaign is automatically archived here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: grio.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => context.go(AppRoutes.studio),
                      icon: const Icon(Icons.bolt_rounded, size: 17),
                      label: const Text('Launch Studio Generator'),
                    ),
                  ],
                ),
              )
            else if (filtered.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: grio.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: grio.borderSubtle),
                ),
                child: Column(
                  children: [
                    Icon(Icons.search_off_rounded,
                        size: 32, color: grio.textTertiary),
                    const SizedBox(height: 8),
                    Text(
                      'No matching campaigns found',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: grio.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () {
                        _searchController.clear();
                        notifier.clearFilters();
                      },
                      child: const Text('Clear Filters'),
                    ),
                  ],
                ),
              )
            else
              ResponsiveTwoColumnList(
                twoColumnBreakpoint: 760,
                verticalSpacing: 12,
                children: [
                  for (final camp in filtered)
                    _CampaignHistoryCard(
                      campaign: camp,
                      isConfirmingDelete: _deleteConfirmId == camp.id,
                      isDeleting: history.deletingId == camp.id,
                      onInspect: () =>
                          context.push(AppRoutes.campaignDetailsPath(camp.id)),
                      onOpenInStudio: () {
                        ref
                            .read(studioProvider.notifier)
                            .hydrateCampaignModel(camp);
                        context.go(AppRoutes.studio);
                      },
                      onRequestDelete: () =>
                          setState(() => _deleteConfirmId = camp.id),
                      onCancelDelete: () =>
                          setState(() => _deleteConfirmId = null),
                      onConfirmDelete: () async {
                        final ok = await notifier.deleteCampaign(camp.id);
                        if (ok && mounted) {
                          setState(() => _deleteConfirmId = null);
                        }
                      },
                    ),
                ],
              ),
          ],
        ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.dotColor,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    final grio = context.grio;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? grio.accentBlueSubtle : grio.elevated,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? grio.accentBlue : grio.borderSubtle,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dotColor != null) ...[
              Container(
                width: 8,
                height: 8,
                decoration:
                    BoxDecoration(color: dotColor, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? grio.accentBlue : grio.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CampaignHistoryCard extends StatelessWidget {
  const _CampaignHistoryCard({
    required this.campaign,
    required this.isConfirmingDelete,
    required this.isDeleting,
    required this.onInspect,
    required this.onOpenInStudio,
    required this.onRequestDelete,
    required this.onCancelDelete,
    required this.onConfirmDelete,
  });

  final CampaignModel campaign;
  final bool isConfirmingDelete;
  final bool isDeleting;
  final VoidCallback onInspect;
  final VoidCallback onOpenInStudio;
  final VoidCallback onRequestDelete;
  final VoidCallback onCancelDelete;
  final VoidCallback onConfirmDelete;

  @override
  Widget build(BuildContext context) {
    final grio = context.grio;
    return InkWell(
      onTap: onInspect,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: grio.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: grio.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: grio.elevated,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: grio.borderSubtle),
                  ),
                  child: Text(
                    AngleOptionsData.shortLabelFor(campaign.angleStyle),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: grio.textSecondary,
                    ),
                  ),
                ),
                Row(
                  children: [
                    Icon(Icons.calendar_today_outlined,
                        size: 12, color: grio.textTertiary),
                    const SizedBox(width: 4),
                    Text(
                      DateFormatter.formatRelative(campaign.createdAt),
                      style: TextStyle(
                        fontSize: 11,
                        fontFamily: 'monospace',
                        color: grio.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              campaign.topic,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: grio.textPrimary,
              ),
            ),
            if (campaign.targetAudience != null &&
                campaign.targetAudience!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Audience: ${campaign.targetAudience}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: grio.textSecondary),
              ),
            ],
            const SizedBox(height: 12),
            Divider(height: 1, color: grio.borderSubtle.withValues(alpha: 0.6)),
            const SizedBox(height: 10),
            Row(
              children: [
                ...campaign.cards.take(6).map((c) {
                  final cfg = PlatformConstants.configForApiKey(c.platform);
                  return Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsets.only(right: 5),
                    decoration: BoxDecoration(
                      color: cfg?.brandColor ?? Colors.white,
                      shape: BoxShape.circle,
                    ),
                  );
                }),
                if (campaign.cards.length > 6)
                  Text(
                    '+${campaign.cards.length - 6}',
                    style: TextStyle(
                      fontSize: 11,
                      fontFamily: 'monospace',
                      color: grio.textTertiary,
                    ),
                  ),
                const Spacer(),
                Text(
                  '${campaign.cards.length} ${campaign.cards.length == 1 ? 'Platform' : 'Platforms'}',
                  style: TextStyle(fontSize: 11.5, color: grio.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OutlinedButton.icon(
                  onPressed: onOpenInStudio,
                  icon: Icon(
                    Icons.bolt_rounded,
                    size: 15,
                    color: grio.accentBlue,
                  ),
                  label: const Text('Open in Studio'),
                ),
                if (isConfirmingDelete)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: grio.elevated,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: GrioColors.statusDanger.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Delete?',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: GrioColors.statusDanger,
                          ),
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: isDeleting ? null : onConfirmDelete,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: GrioColors.statusDanger,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              isDeleting ? '...' : 'Yes',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: onCancelDelete,
                          child: Text(
                            'No',
                            style: TextStyle(
                              fontSize: 11,
                              color: grio.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  IconButton(
                    tooltip: 'Delete campaign',
                    onPressed: onRequestDelete,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      size: 19,
                      color: grio.textTertiary,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
