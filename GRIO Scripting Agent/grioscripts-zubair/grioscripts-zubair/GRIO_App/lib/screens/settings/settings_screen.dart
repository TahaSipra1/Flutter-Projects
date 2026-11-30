import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/network_status_provider.dart';
import '../../core/theme/grio_colors.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/inline_notice_banner.dart';
import '../../widgets/responsive_container.dart';

/// Settings screen for configuring public API Base URL, testing backend connectivity,
/// switching Dark/Light theme, and setting default Brand Voice & Audience.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final TextEditingController _urlController;
  late final TextEditingController _audienceController;
  bool _testingConnection = false;
  ({bool reachable, String message})? _connectionStatus;
  String? _savedMessage;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsProvider);
    _urlController = TextEditingController(text: settings.apiBaseUrl);
    _audienceController = TextEditingController(text: settings.defaultAudience);
  }

  @override
  void dispose() {
    _urlController.dispose();
    _audienceController.dispose();
    super.dispose();
  }

  Future<void> _saveUrlAndTest() async {
    final raw = _urlController.text.trim();
    final res = await ref.read(settingsProvider.notifier).updateApiBaseUrl(raw);
    if (!mounted) return;

    if (!res.ok) {
      setState(() {
        _testingConnection = false;
        _connectionStatus = (
          reachable: false,
          message: res.error ?? 'Invalid backend URL.',
        );
      });
      return;
    }

    if (_urlController.text.trim() != res.resolvedUrl) {
      _urlController.text = res.resolvedUrl;
    }

    setState(() {
      _testingConnection = true;
      _connectionStatus = null;
      _savedMessage = raw.isEmpty
          ? 'Reset to default production backend URL.'
          : 'Saved API Base URL.';
    });

    final result = await ref.read(settingsProvider.notifier).testConnection();
    if (!mounted) return;
    if (result.reachable) {
      ref.read(networkStatusProvider.notifier).markOnline();
    }
    setState(() {
      _testingConnection = false;
      _connectionStatus = (
        reachable: result.reachable,
        message: result.message,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final grio = context.grio;
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      backgroundColor: grio.canvas,
      appBar: AppBar(
        backgroundColor: grio.surface,
        title: const Text(
          'Settings & Backend',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: ResponsiveConstrainedBody(
        maxWidth: 760,
        child: ListView(
          padding: const EdgeInsets.all(16),
        children: [
          if (_savedMessage != null) ...[
            InlineNoticeBanner(
              message: _savedMessage!,
              tone: NoticeTone.info,
              onDismiss: () => setState(() => _savedMessage = null),
            ),
            const SizedBox(height: 12),
          ],

          // Backend Connection Card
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
                  'GRIO Backend API Base URL',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: grio.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Default production URL: ${ApiConstants.defaultBaseUrl}. Leave blank and tap Test Connection to reset to default.',
                  style: TextStyle(fontSize: 12, color: grio.textSecondary),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _urlController,
                  keyboardType: TextInputType.url,
                  style: TextStyle(
                    fontSize: 13,
                    fontFamily: 'monospace',
                    color: grio.textPrimary,
                  ),
                  decoration: const InputDecoration(
                    hintText: ApiConstants.productionFallbackUrl,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    ActionChip(
                      label: const Text('Production Default (HTTPS)'),
                      backgroundColor: grio.elevated,
                      side: BorderSide(color: grio.borderSubtle),
                      labelStyle:
                          TextStyle(fontSize: 11, color: grio.textSecondary),
                      onPressed: () =>
                          _urlController.text = ApiConstants.defaultBaseUrl,
                    ),
                    if (!kReleaseMode) ...[
                      ActionChip(
                        label: const Text('Debug Localhost'),
                        backgroundColor: grio.elevated,
                        side: BorderSide(color: grio.borderSubtle),
                        labelStyle:
                            TextStyle(fontSize: 11, color: grio.textSecondary),
                        onPressed: () =>
                            _urlController.text = 'http://localhost:3004',
                      ),
                      ActionChip(
                        label: const Text('Debug Emulator (10.0.2.2)'),
                        backgroundColor: grio.elevated,
                        side: BorderSide(color: grio.borderSubtle),
                        labelStyle:
                            TextStyle(fontSize: 11, color: grio.textSecondary),
                        onPressed: () =>
                            _urlController.text = 'http://10.0.2.2:3004',
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _testingConnection ? null : _saveUrlAndTest,
                    icon: _testingConnection
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.wifi_tethering_rounded, size: 18),
                    label: Text(
                      _testingConnection
                          ? 'Testing /health...'
                          : 'Test Connection (/health)',
                    ),
                  ),
                ),
                if (_connectionStatus != null) ...[
                  const SizedBox(height: 12),
                  InlineNoticeBanner(
                    message: _connectionStatus!.message,
                    tone: _connectionStatus!.reachable
                        ? NoticeTone.success
                        : NoticeTone.danger,
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Appearance & Theme Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: grio.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: grio.borderSubtle),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Apple Dark Mode',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: grio.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Enforces #121212 Obsidian Canvas (DESIGN.md default)',
                        style:
                            TextStyle(fontSize: 12, color: grio.textSecondary),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: settings.themeMode == ThemeMode.dark,
                  activeThumbColor: grio.accentBlue,
                  onChanged: (isDark) {
                    ref.read(settingsProvider.notifier).updateThemeMode(
                          isDark ? ThemeMode.dark : ThemeMode.light,
                        );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Default Audience & Brand Voice Card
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
                  'Default Studio Preferences',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: grio.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Default Brand Voice',
                  style: TextStyle(fontSize: 12, color: grio.textSecondary),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: settings.brandVoiceId,
                  dropdownColor: grio.elevated,
                  items: BrandVoicePresets.presets
                      .map(
                        (p) => DropdownMenuItem<String>(
                          value: p.id,
                          child: Text(
                            p.label,
                            style: TextStyle(
                              fontSize: 13,
                              color: grio.textPrimary,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      ref.read(settingsProvider.notifier).updateBrandVoice(val);
                    }
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  'Default Target Audience',
                  style: TextStyle(fontSize: 12, color: grio.textSecondary),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _audienceController,
                  maxLength: ApiConstants.audienceMaxLength,
                  style: TextStyle(fontSize: 13, color: grio.textPrimary),
                  decoration: const InputDecoration(
                    hintText: 'e.g. Bootstrapped SaaS founders',
                    counterText: '',
                  ),
                  onSubmitted: (val) async {
                    await ref
                        .read(settingsProvider.notifier)
                        .updateDefaultAudience(val);
                    if (mounted) {
                      setState(
                        () => _savedMessage = 'Default audience saved.',
                      );
                    }
                  },
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton(
                    onPressed: () async {
                      await ref
                          .read(settingsProvider.notifier)
                          .updateDefaultAudience(_audienceController.text);
                      if (mounted) {
                        setState(
                          () => _savedMessage = 'Default preferences saved.',
                        );
                      }
                    },
                    child: const Text('Save Preferences'),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () async {
              await ref.read(settingsProvider.notifier).resetToDefaults();
              _urlController.text = ApiConstants.defaultBaseUrl;
              _audienceController.text = '';
              if (mounted) {
                setState(() {
                  _connectionStatus = null;
                  _savedMessage = 'Reset settings to defaults.';
                });
              }
            },
            icon: const Icon(Icons.restore_rounded, size: 17),
            label: const Text('Reset All Settings to Defaults'),
          ),
        ],
        ),
      ),
    );
  }
}
