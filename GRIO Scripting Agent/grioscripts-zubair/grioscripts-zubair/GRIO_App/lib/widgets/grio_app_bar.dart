import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/l10n/grio_localizations.dart';
import '../core/theme/grio_colors.dart';
import '../routing/app_router.dart';
import 'grio_brand_mark.dart';

/// Top App Bar preserving GRIO's brand mark, version tag, and 14-network active indicator.
class GrioAppBar extends StatelessWidget implements PreferredSizeWidget {
  const GrioAppBar({
    super.key,
    this.subtitleTag = 'v1.0 STUDIO',
    this.actions,
    this.showSettingsShortcut = true,
  });

  final String subtitleTag;
  final List<Widget>? actions;
  final bool showSettingsShortcut;

  @override
  Size get preferredSize => const Size.fromHeight(62);

  @override
  Widget build(BuildContext context) {
    final grio = context.grio;
    return AppBar(
      toolbarHeight: 62,
      backgroundColor: grio.surface,
      titleSpacing: 16,
      title: Row(
        children: [
          const GrioBrandMark(size: 36, borderRadius: 10),
          const SizedBox(width: 10),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      context.l10n.appTitle,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                        color: grio.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: grio.elevated,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: grio.borderSubtle),
                        ),
                        child: Text(
                          subtitleTag,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'monospace',
                            color: grio.accentBlue,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  context.l10n.engineTagline,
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
      actions: [
        ...?actions,
        Builder(
          builder: (context) {
            final isCompact = MediaQuery.sizeOf(context).width < 420;
            return Container(
              margin: const EdgeInsets.only(right: 6),
              padding: EdgeInsets.symmetric(
                horizontal: isCompact ? 8 : 10,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: grio.elevated,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: grio.borderSubtle),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: GrioColors.statusSuccess,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    isCompact ? '14' : '14 Networks',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: grio.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        if (showSettingsShortcut)
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push(AppRoutes.settings),
            icon: Icon(
              Icons.tune_rounded,
              size: 20,
              color: grio.textSecondary,
            ),
          ),
        const SizedBox(width: 4),
      ],
    );
  }
}
