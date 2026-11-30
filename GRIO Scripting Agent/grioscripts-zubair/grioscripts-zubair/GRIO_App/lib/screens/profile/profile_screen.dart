import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/api_constants.dart';
import '../../core/theme/grio_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/history_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/studio_provider.dart';
import '../../routing/app_router.dart';
import '../../widgets/grio_app_bar.dart';
import '../../widgets/responsive_container.dart';

/// User Profile screen displaying active workspace identity, brand voice defaults,
/// backend status shortcut, and sign out action.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final grio = context.grio;
    final auth = ref.watch(authProvider);
    final settings = ref.watch(settingsProvider);
    final history = ref.watch(historyProvider);
    final user = auth.user;

    return Scaffold(
      backgroundColor: grio.canvas,
      appBar: const GrioAppBar(subtitleTag: 'PROFILE'),
      body: ResponsiveConstrainedBody(
        maxWidth: 760,
        child: ListView(
          padding: const EdgeInsets.all(16),
        children: [
          // User Header Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: grio.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: grio.borderSubtle),
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: grio.accentBlueSubtle,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: grio.accentBlue.withValues(alpha: 0.4),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    user?.initials ?? 'G',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: grio.accentBlue,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.displayName ?? 'Developer User',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: grio.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user?.displayEmail ?? 'dev@grio.local',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: grio.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: GrioColors.statusSuccess.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color:
                                GrioColors.statusSuccess.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          '${user?.providerLabel ?? 'Workspace'} • ${user?.id ?? 'dev-user-001'}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w600,
                            color: GrioColors.statusSuccess,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Brand Voice Profile Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: grio.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: grio.borderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Brand Voice Identity',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: grio.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Applied as your default Studio voice profile across all 14 networks.',
                  style: TextStyle(fontSize: 12, color: grio.textSecondary),
                ),
                const SizedBox(height: 12),
                ...BrandVoicePresets.presets.map((preset) {
                  final selected = settings.brandVoiceId == preset.id;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: () {
                        ref
                            .read(settingsProvider.notifier)
                            .updateBrandVoice(preset.id);
                        ref
                            .read(studioProvider.notifier)
                            .setBrandVoice(preset.id);
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: selected
                              ? grio.accentBlueSubtle
                              : grio.elevated.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color:
                                selected ? grio.accentBlue : grio.borderSubtle,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    preset.label,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: grio.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    preset.description,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: grio.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (selected)
                              Icon(
                                Icons.check_circle_rounded,
                                size: 18,
                                color: grio.accentBlue,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Workspace & Navigation Links
          Container(
            decoration: BoxDecoration(
              color: grio.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: grio.borderSubtle),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.dns_outlined, color: grio.accentBlue),
                  title: Text(
                    'Backend API & Theme Settings',
                    style: TextStyle(fontSize: 13.5, color: grio.textPrimary),
                  ),
                  subtitle: Text(
                    settings.apiBaseUrl,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontFamily: 'monospace',
                      color: grio.textSecondary,
                    ),
                  ),
                  trailing: Icon(Icons.chevron_right_rounded,
                      color: grio.textTertiary),
                  onTap: () => context.push(AppRoutes.settings),
                ),
                Divider(height: 1, color: grio.borderSubtle),
                ListTile(
                  leading: const Icon(Icons.folder_outlined,
                      color: GrioColors.statusSuccess),
                  title: Text(
                    'Saved Campaigns',
                    style: TextStyle(fontSize: 13.5, color: grio.textPrimary),
                  ),
                  subtitle: Text(
                    '${history.campaigns.length} archived campaigns',
                    style: TextStyle(fontSize: 11.5, color: grio.textSecondary),
                  ),
                  trailing: Icon(Icons.chevron_right_rounded,
                      color: grio.textTertiary),
                  onTap: () => context.go(AppRoutes.history),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          OutlinedButton.icon(
            onPressed: () => ref.read(authProvider.notifier).signOut(),
            style: OutlinedButton.styleFrom(
              foregroundColor: GrioColors.statusDanger,
              side: BorderSide(
                color: GrioColors.statusDanger.withValues(alpha: 0.4),
              ),
            ),
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text('Sign Out of Workspace'),
          ),
        ],
        ),
      ),
    );
  }
}
