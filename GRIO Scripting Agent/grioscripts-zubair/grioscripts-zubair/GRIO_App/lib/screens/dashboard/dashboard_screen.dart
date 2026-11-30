import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/api_constants.dart';
import '../../core/constants/platform_constants.dart';
import '../../core/l10n/grio_localizations.dart';
import '../../core/theme/grio_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../providers/auth_provider.dart';
import '../../providers/history_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/studio_provider.dart';
import '../../routing/app_router.dart';
import '../../widgets/grio_app_bar.dart';
import '../../widgets/responsive_container.dart';

/// Main Dashboard screen summarizing active networks, recent campaigns, and quick actions.
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (ref.read(historyProvider).campaigns.isEmpty) {
        ref.read(historyProvider.notifier).fetchCampaigns();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final grio = context.grio;
    final auth = ref.watch(authProvider);
    final history = ref.watch(historyProvider);
    final settings = ref.watch(settingsProvider);
    final studio = ref.watch(studioProvider);

    final totalCards = history.campaigns.fold<int>(
      0,
      (sum, c) => sum + c.cards.length,
    );

    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: grio.canvas,
      appBar: GrioAppBar(subtitleTag: l10n.dashboardSubtitle),
      body: ResponsiveConstrainedBody(
        child: RefreshIndicator(
          onRefresh: () => ref.read(historyProvider.notifier).fetchCampaigns(),
          color: grio.accentBlue,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Hero welcome banner
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: grio.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: grio.borderSubtle),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back, ${auth.user?.displayName ?? 'Founder'}',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                        color: grio.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Turn one core product insight into 14 platform-native, zero-slop distribution scripts.',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: grio.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => context.go(AppRoutes.studio),
                          icon: const Icon(Icons.bolt_rounded, size: 18),
                          label: Text(l10n.openAiStudio),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => context.go(AppRoutes.history),
                          icon: const Icon(Icons.folder_outlined, size: 17),
                          label: Text(l10n.library),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 14),

            // Metrics Grid
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Campaigns',
                    value: '${history.campaigns.length}',
                    icon: Icons.layers_outlined,
                    tint: grio.accentBlue,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    label: 'Generated Cards',
                    value: '$totalCards',
                    icon: Icons.article_outlined,
                    tint: GrioColors.statusSuccess,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    label: 'Active Channels',
                    value: '${studio.selectedPlatforms.length}/14',
                    icon: Icons.hub_outlined,
                    tint: GrioColors.statusWarning,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Quick Topic Launchers (matching SAMPLE_IDEAS in StudioControls.tsx)
            Text(
              l10n.quickLaunchIdeas,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: grio.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            ResponsiveTwoColumnList(
              twoColumnBreakpoint: 760,
              verticalSpacing: 8,
              children: [
                for (final idea in kSampleIdeas)
                  InkWell(
                    onTap: () {
                      ref.read(studioProvider.notifier).setTopic(idea);
                      ref.read(studioProvider.notifier).setMobileTab(0);
                      context.go(AppRoutes.studio);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: grio.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: grio.borderSubtle),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            size: 16,
                            color: grio.accentBlue,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '"$idea"',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: grio.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 13,
                            color: grio.textTertiary,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 16),

            // Recent Campaigns
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.recentCampaigns,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: grio.textSecondary,
                  ),
                ),
                TextButton(
                  onPressed: () => context.go(AppRoutes.history),
                  child: Text(
                    l10n.viewAll,
                    style: TextStyle(fontSize: 12, color: grio.accentBlue),
                  ),
                ),
              ],
            ),

            if (history.isLoading && history.campaigns.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: CircularProgressIndicator(color: grio.accentBlue),
                ),
              )
            else if (history.error != null && history.campaigns.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: grio.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: GrioColors.statusDanger.withValues(alpha: 0.45)),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      size: 32,
                      color: GrioColors.statusDanger,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      history.error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: grio.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () =>
                          ref.read(historyProvider.notifier).fetchCampaigns(),
                      icon: const Icon(Icons.refresh_rounded, size: 17),
                      label: const Text('Retry Connection'),
                    ),
                  ],
                ),
              )
            else if (history.campaigns.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: grio.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: grio.borderSubtle),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.folder_open_rounded,
                      size: 32,
                      color: grio.textTertiary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No saved campaigns yet. Launch your first generation in Studio.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: grio.textSecondary,
                      ),
                    ),
                  ],
                ),
              )
            else
              ResponsiveTwoColumnList(
                twoColumnBreakpoint: 760,
                verticalSpacing: 10,
                children: [
                  for (final camp in history.campaigns.take(4))
                    InkWell(
                      onTap: () =>
                          context.push(AppRoutes.campaignDetailsPath(camp.id)),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.all(14),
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
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: grio.elevated,
                                    borderRadius: BorderRadius.circular(6),
                                    border:
                                        Border.all(color: grio.borderSubtle),
                                  ),
                                  child: Text(
                                    AngleOptionsData.shortLabelFor(
                                        camp.angleStyle),
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: grio.textSecondary,
                                    ),
                                  ),
                                ),
                                Text(
                                  DateFormatter.formatRelative(camp.createdAt),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontFamily: 'monospace',
                                    color: grio.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              camp.topic,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: grio.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                ...camp.cards.take(6).map((card) {
                                  final cfg = PlatformConstants.configForApiKey(
                                      card.platform);
                                  return Container(
                                    width: 9,
                                    height: 9,
                                    margin: const EdgeInsets.only(right: 5),
                                    decoration: BoxDecoration(
                                      color: cfg != null
                                          ? GrioColors.adaptiveBrandColor(
                                              cfg.brandColor,
                                              Theme.of(context).brightness,
                                            )
                                          : grio.accentBlue,
                                      shape: BoxShape.circle,
                                    ),
                                  );
                                }),
                                const Spacer(),
                                Text(
                                  '${camp.cards.length} Platforms',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: grio.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),

            const SizedBox(height: 12),
            // Backend Endpoint Footer Info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: grio.surface.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: grio.borderSubtle),
              ),
              child: Row(
                children: [
                  Icon(Icons.dns_outlined, size: 16, color: grio.textSecondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Backend: ${settings.apiBaseUrl}',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontFamily: 'monospace',
                        color: grio.textSecondary,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.push(AppRoutes.settings),
                    child: Text(
                      l10n.configure,
                      style: TextStyle(fontSize: 11.5, color: grio.accentBlue),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.tint,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final grio = context.grio;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: grio.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: grio.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: tint),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: grio.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, color: grio.textSecondary),
          ),
        ],
      ),
    );
  }
}
