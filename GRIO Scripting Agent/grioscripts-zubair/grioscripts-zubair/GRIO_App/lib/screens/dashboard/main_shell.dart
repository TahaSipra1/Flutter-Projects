import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/grio_localizations.dart';
import '../../core/network/network_status_provider.dart';
import '../../core/theme/grio_colors.dart';
import '../../core/theme/grio_theme.dart';
import '../../widgets/grio_brand_mark.dart';

/// Adaptive Material 3 navigation shell:
/// - Mobile (< 600px): Bottom NavigationBar
/// - Tablet & Windows Desktop (>= 600px): Side NavigationRail (extended at >= 1100px)
class MainShell extends ConsumerWidget {
  const MainShell({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  void _onSelect(int idx) {
    navigationShell.goBranch(
      idx,
      initialLocation: idx == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final grio = context.grio;
    final l10n = context.l10n;
    final netStatus = ref.watch(networkStatusProvider);
    final width = MediaQuery.sizeOf(context).width;
    final isTabletOrDesktop = width >= GrioBreakpoints.tablet;
    final isDesktopExtended = width >= GrioBreakpoints.desktop;

    final bodyWithOfflineBanner = Column(
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: netStatus.showStatusBanner
              ? Material(
                  color: (netStatus.isOffline
                          ? GrioColors.statusWarning
                          : grio.accentBlue)
                      .withValues(alpha: 0.14),
                  child: SafeArea(
                    bottom: false,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: (netStatus.isOffline
                                    ? GrioColors.statusWarning
                                    : grio.accentBlue)
                                .withValues(alpha: 0.4),
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          if (netStatus.isOffline)
                            const Icon(
                              Icons.wifi_off_rounded,
                              size: 16,
                              color: GrioColors.statusWarning,
                            )
                          else
                            SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: grio.accentBlue,
                              ),
                            ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              netStatus.friendlyNotice ??
                                  'Offline mode — your edits stay safe.',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: grio.textPrimary,
                              ),
                            ),
                          ),
                          if (netStatus.isOffline) ...[
                            const SizedBox(width: 8),
                            TextButton(
                              onPressed: netStatus.isChecking
                                  ? null
                                  : () => ref
                                      .read(networkStatusProvider.notifier)
                                      .checkConnectivity(),
                              style: TextButton.styleFrom(
                                minimumSize: const Size(0, 30),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                              ),
                              child: Text(
                                netStatus.isChecking
                                    ? 'Checking...'
                                    : l10n.retry,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: GrioColors.statusWarning,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        Expanded(child: navigationShell),
      ],
    );

    if (isTabletOrDesktop) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _onSelect,
              extended: isDesktopExtended,
              minWidth: 72,
              minExtendedWidth: 204,
              leading: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isDesktopExtended ? 14 : 8,
                  vertical: 16,
                ),
                child: isDesktopExtended
                    ? SizedBox(
                        width: 176,
                        child: Row(
                          children: [
                            const GrioBrandMark(size: 34, borderRadius: 9),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    l10n.appTitle,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: grio.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    'Workspace',
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: grio.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                    : const GrioBrandMark(size: 36, borderRadius: 10),
              ),
              destinations: [
                NavigationRailDestination(
                  icon: const Icon(Icons.dashboard_outlined),
                  selectedIcon: const Icon(Icons.dashboard_rounded),
                  label: Text(l10n.navDashboard),
                ),
                NavigationRailDestination(
                  icon: const Icon(Icons.bolt_outlined),
                  selectedIcon: const Icon(Icons.bolt_rounded),
                  label: Text(l10n.navStudio),
                ),
                NavigationRailDestination(
                  icon: const Icon(Icons.folder_outlined),
                  selectedIcon: const Icon(Icons.folder_rounded),
                  label: Text(l10n.navHistory),
                ),
                NavigationRailDestination(
                  icon: const Icon(Icons.person_outline_rounded),
                  selectedIcon: const Icon(Icons.person_rounded),
                  label: Text(l10n.navProfile),
                ),
              ],
            ),
            VerticalDivider(width: 1, color: grio.borderSubtle),
            Expanded(child: bodyWithOfflineBanner),
          ],
        ),
      );
    }

    return Scaffold(
      body: bodyWithOfflineBanner,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: grio.borderSubtle, width: 1)),
        ),
        child: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: _onSelect,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.dashboard_outlined),
              selectedIcon: const Icon(Icons.dashboard_rounded),
              label: l10n.navDashboard,
            ),
            NavigationDestination(
              icon: const Icon(Icons.bolt_outlined),
              selectedIcon: const Icon(Icons.bolt_rounded),
              label: l10n.navStudio,
            ),
            NavigationDestination(
              icon: const Icon(Icons.folder_outlined),
              selectedIcon: const Icon(Icons.folder_rounded),
              label: l10n.navHistory,
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline_rounded),
              selectedIcon: const Icon(Icons.person_rounded),
              label: l10n.navProfile,
            ),
          ],
        ),
      ),
    );
  }
}
