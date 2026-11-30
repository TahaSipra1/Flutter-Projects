import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/api_constants.dart';
import '../../core/constants/platform_constants.dart';
import '../../core/theme/grio_colors.dart';
import '../../models/platform_config.dart';
import '../../providers/studio_provider.dart';
import '../../routing/app_router.dart';
import '../../widgets/campaign_card_widget.dart';
import '../../widgets/category_filter_bar.dart';
import '../../widgets/grio_app_bar.dart';
import '../../widgets/inline_notice_banner.dart';
import '../../widgets/platform_chips_grid.dart';
import '../../widgets/responsive_container.dart';
import '../../widgets/sub_options_panel.dart';
import '../generation/generation_progress_sheet.dart';

/// Flagship GRIO AI Content Studio Screen.
/// Adapts responsively:
/// - Mobile (< 900px): 2-tab switcher [Configure] / [Canvas (X Ready)]
/// - Tablet / Desktop (>= 900px): 380px fixed Left Controls + Right Progressive Canvas
class StudioScreen extends ConsumerStatefulWidget {
  const StudioScreen({
    super.key,
    this.initialCampaignId,
  });

  final String? initialCampaignId;

  @override
  ConsumerState<StudioScreen> createState() => _StudioScreenState();
}

class _StudioScreenState extends ConsumerState<StudioScreen> {
  late final TextEditingController _topicController;
  late final TextEditingController _audienceController;
  String? _lastLoadedCampaignId;

  @override
  void initState() {
    super.initState();
    final studio = ref.read(studioProvider);
    _topicController = TextEditingController(text: studio.topic);
    _audienceController = TextEditingController(text: studio.targetAudience);

    if (widget.initialCampaignId != null &&
        widget.initialCampaignId!.isNotEmpty) {
      _lastLoadedCampaignId = widget.initialCampaignId;
      Future.microtask(() {
        ref
            .read(studioProvider.notifier)
            .loadCampaignById(widget.initialCampaignId!);
      });
    }
  }

  @override
  void didUpdateWidget(covariant StudioScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCampaignId != null &&
        widget.initialCampaignId!.isNotEmpty &&
        widget.initialCampaignId != _lastLoadedCampaignId) {
      _lastLoadedCampaignId = widget.initialCampaignId;
      Future.microtask(() {
        ref
            .read(studioProvider.notifier)
            .loadCampaignById(widget.initialCampaignId!);
      });
    }
  }

  @override
  void dispose() {
    _topicController.dispose();
    _audienceController.dispose();
    super.dispose();
  }

  void _syncControllers(StudioState studio) {
    if (_topicController.text != studio.topic) {
      _topicController.text = studio.topic;
      _topicController.selection =
          TextSelection.collapsed(offset: studio.topic.length);
    }
    if (_audienceController.text != studio.targetAudience) {
      _audienceController.text = studio.targetAudience;
      _audienceController.selection =
          TextSelection.collapsed(offset: studio.targetAudience.length);
    }
  }

  void _openProgressSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const GenerationProgressSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final grio = context.grio;
    final studio = ref.watch(studioProvider);
    ref.listen<StudioState>(studioProvider, (_, next) {
      _syncControllers(next);
    });

    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 900;
    final leftPanelWidth = width >= 1200 ? 410.0 : 350.0;

    return Scaffold(
      backgroundColor: grio.canvas,
      appBar: const GrioAppBar(subtitleTag: 'v1.0 STUDIO'),
      body: Column(
        children: [
          if (studio.isLoadingCampaign)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: grio.accentBlueSubtle,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: grio.accentBlue,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Hydrating campaign from database into Studio...',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: grio.accentBlue,
                    ),
                  ),
                ],
              ),
            ),
          if (studio.loadError != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: InlineNoticeBanner(
                message: studio.loadError!,
                tone: NoticeTone.danger,
              ),
            ),
          if (!isWide)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: grio.surface,
                border: Border(bottom: BorderSide(color: grio.borderSubtle)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _MobileTabButton(
                      icon: Icons.tune_rounded,
                      label: 'Configure',
                      selected: studio.mobileTabIndex == 0,
                      onTap: () =>
                          ref.read(studioProvider.notifier).setMobileTab(0),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _MobileTabButton(
                      icon: Icons.grid_view_rounded,
                      label: 'Canvas (${studio.readyCardsCount} Ready)',
                      selected: studio.mobileTabIndex == 1,
                      onTap: () =>
                          ref.read(studioProvider.notifier).setMobileTab(1),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: leftPanelWidth,
                        child: _buildControlsPanel(context, studio),
                      ),
                      VerticalDivider(width: 1, color: grio.borderSubtle),
                      Expanded(child: _buildCanvasPanel(context, studio)),
                    ],
                  )
                : studio.mobileTabIndex == 0
                    ? _buildControlsPanel(context, studio)
                    : _buildCanvasPanel(context, studio),
          ),
        ],
      ),
    );
  }

  Widget _buildControlsPanel(BuildContext context, StudioState studio) {
    final grio = context.grio;
    final notifier = ref.read(studioProvider.notifier);
    final topicCharsLeft = ApiConstants.topicMaxLength - studio.topic.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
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
            // Controls Header
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: grio.accentBlueSubtle,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: grio.accentBlue.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Icon(
                    Icons.tune_rounded,
                    size: 16,
                    color: grio.accentBlue,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Distribution Controls',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: grio.textPrimary,
                        ),
                      ),
                      Text(
                        'Configure parameters & 14 channels',
                        style: TextStyle(
                          fontSize: 11,
                          color: grio.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (studio.topic.isNotEmpty)
                  TextButton.icon(
                    onPressed: notifier.clearInputs,
                    icon: Icon(
                      Icons.rotate_left_rounded,
                      size: 14,
                      color: grio.textTertiary,
                    ),
                    label: Text(
                      'Clear',
                      style: TextStyle(fontSize: 11, color: grio.textTertiary),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(height: 1, color: grio.borderSubtle.withValues(alpha: 0.7)),
            const SizedBox(height: 14),

            // 1. Topic / Core Idea
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: RichText(
                    overflow: TextOverflow.ellipsis,
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: grio.textPrimary,
                      ),
                      children: [
                        const TextSpan(text: 'TOPIC / CORE IDEA '),
                        TextSpan(
                          text: '*',
                          style: TextStyle(color: grio.accentBlue),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${studio.topic.length} / ${ApiConstants.topicMaxLength}',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontFamily: 'monospace',
                    fontWeight: topicCharsLeft < 100
                        ? FontWeight.w700
                        : FontWeight.w400,
                    color: topicCharsLeft < 100
                        ? GrioColors.statusWarning
                        : grio.textTertiary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _topicController,
              maxLines: 4,
              maxLength: ApiConstants.topicMaxLength,
              style: TextStyle(
                fontSize: 13,
                height: 1.45,
                color: grio.textPrimary,
              ),
              decoration: const InputDecoration(
                hintText:
                    'Enter product topic, launch narrative, engineering postmortem, or growth milestone...',
                counterText: '',
              ),
              onChanged: notifier.setTopic,
            ),

            if (studio.topic.isEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    size: 12,
                    color: grio.accentBlue,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Quick inspiration:',
                    style: TextStyle(fontSize: 10.5, color: grio.textTertiary),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ...kSampleIdeas.map((idea) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: InkWell(
                    onTap: () => notifier.setTopic(idea),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: grio.elevated.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: grio.borderSubtle.withValues(alpha: 0.7),
                        ),
                      ),
                      child: Text(
                        '"$idea"',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: grio.textSecondary,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],

            const SizedBox(height: 14),

            // 2. Angle / Tonology Selector
            RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: grio.textPrimary,
                ),
                children: [
                  const TextSpan(text: 'ANGLE / TONOLOGY '),
                  TextSpan(
                    text: '*',
                    style: TextStyle(color: grio.accentBlue),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: studio.angleStyle,
              dropdownColor: grio.elevated,
              isExpanded: true,
              items: AngleOptionsData.options
                  .map(
                    (opt) => DropdownMenuItem<String>(
                      value: opt.id,
                      child: Text(
                        opt.label,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: grio.textPrimary,
                        ),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) notifier.setAngleStyle(val);
              },
            ),
            const SizedBox(height: 5),
            Text(
              AngleOptionsData.descriptionFor(studio.angleStyle),
              style: TextStyle(fontSize: 11, color: grio.textTertiary),
            ),

            const SizedBox(height: 14),

            // 3. Brand Voice Selector
            Text(
              'BRAND VOICE PROFILE',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: grio.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: studio.brandVoiceId,
              dropdownColor: grio.elevated,
              isExpanded: true,
              items: BrandVoicePresets.presets
                  .map(
                    (v) => DropdownMenuItem<String>(
                      value: v.id,
                      child: Text(
                        '${v.label} — ${v.description}',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12.5, color: grio.textPrimary),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) notifier.setBrandVoice(val);
              },
            ),

            const SizedBox(height: 14),

            // 4. Target Audience Input
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: RichText(
                    overflow: TextOverflow.ellipsis,
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: grio.textPrimary,
                      ),
                      children: [
                        const TextSpan(text: 'TARGET AUDIENCE '),
                        TextSpan(
                          text: '(Optional)',
                          style: TextStyle(
                            color: grio.textTertiary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${studio.targetAudience.length} / ${ApiConstants.audienceMaxLength}',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontFamily: 'monospace',
                    color: grio.textTertiary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _audienceController,
              maxLength: ApiConstants.audienceMaxLength,
              style: TextStyle(fontSize: 13, color: grio.textPrimary),
              decoration: const InputDecoration(
                hintText: 'e.g. Bootstrapped SaaS founders, system architects',
                counterText: '',
              ),
              onChanged: notifier.setTargetAudience,
            ),

            const SizedBox(height: 16),
            Divider(height: 1, color: grio.borderSubtle.withValues(alpha: 0.7)),
            const SizedBox(height: 12),

            // 5. Category Filter Pills
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    'PLATFORM CATEGORIES',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: grio.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Filter chips',
                  style: TextStyle(fontSize: 11, color: grio.textTertiary),
                ),
              ],
            ),
            const SizedBox(height: 8),
            CategoryFilterBar(
              activeCategory: studio.activeSelectorCategory,
              onSelectCategory: notifier.setSelectorCategory,
            ),
            const SizedBox(height: 12),

            // 6. 14 Platform Multi-Select Grid
            PlatformChipsGrid(
              selectedPlatforms: studio.selectedPlatforms,
              activeCategory: studio.activeSelectorCategory,
              onTogglePlatform: notifier.togglePlatform,
              onSelectAllVisible: notifier.selectAllVisible,
              onDeselectAllVisible: notifier.deselectAllVisible,
            ),
            const SizedBox(height: 14),

            // 7. Contextual Sub-Options Drawer
            SubOptionsPanel(
              selectedPlatforms: studio.selectedPlatforms,
              subOptions: studio.subOptions,
              onUpdate: notifier.updateSubOptions,
            ),
            const SizedBox(height: 16),

            // 8. Primary CTA: Generate X Platforms
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: studio.canGenerate ? notifier.generate : null,
                icon: studio.isGenerating
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.bolt_rounded, size: 19),
                label: Text(
                  studio.isGenerating
                      ? 'Generating ${studio.selectedPlatforms.length} Platforms...'
                      : 'Generate ${studio.selectedPlatforms.length} ${studio.selectedPlatforms.length == 1 ? 'Platform' : 'Platforms'}',
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Text(
                  'Real-time SSE streaming',
                  style: TextStyle(fontSize: 11, color: grio.textTertiary),
                ),
                Text(
                  'Zero-slop verified',
                  style: TextStyle(fontSize: 11, color: grio.textTertiary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCanvasPanel(BuildContext context, StudioState studio) {
    final grio = context.grio;
    final notifier = ref.read(studioProvider.notifier);

    if (studio.orderedPlatformIds.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: grio.surface.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: grio.borderSubtle),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: grio.elevated,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: grio.borderSubtle),
                  ),
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    size: 28,
                    color: grio.accentBlue,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Studio Canvas Ready',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: grio.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Select your target channels in Configure, enter your core launch narrative, and tap Generate to stream live, anti-slop distribution cards in parallel.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: grio.textSecondary,
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: const [
                    _FeaturePill(
                      icon: Icons.bolt_rounded,
                      iconColor: GrioColors.accentBlueDark,
                      label: 'Real-time SSE Streaming',
                    ),
                    _FeaturePill(
                      icon: Icons.layers_outlined,
                      iconColor: GrioColors.statusSuccess,
                      label: '14 Native Format Archetypes',
                    ),
                    _FeaturePill(
                      icon: Icons.shield_outlined,
                      iconColor: GrioColors.statusWarning,
                      label: '3-Stage Anti-Slop Engine',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    final filteredIds = studio.activeCanvasCategory == PlatformCategory.all
        ? studio.orderedPlatformIds
        : studio.orderedPlatformIds
            .where(
              (id) =>
                  PlatformConstants.configs[id]?.category ==
                  studio.activeCanvasCategory,
            )
            .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Canvas Header Bar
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
                studio.topic.trim().isNotEmpty
                    ? 'Campaign: ${studio.topic.trim()}'
                    : 'Distribution Campaign',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: grio.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: studio.isGenerating
                          ? grio.accentBlue
                          : (studio.readyCardsCount == 0 &&
                                  studio.errorCardsCount > 0)
                              ? GrioColors.statusDanger
                              : studio.errorCardsCount > 0
                                  ? GrioColors.statusWarning
                                  : GrioColors.statusSuccess,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${studio.readyCardsCount} of ${studio.orderedPlatformIds.length} Platforms Ready',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: grio.textPrimary,
                    ),
                  ),
                  if (studio.errorCardsCount > 0) ...[
                    const SizedBox(width: 6),
                    Text(
                      '(${studio.errorCardsCount} failed)',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: GrioColors.statusDanger,
                      ),
                    ),
                  ],
                  const Spacer(),
                  TextButton(
                    onPressed: _openProgressSheet,
                    child: Text(
                      studio.isGenerating ? 'Live Progress' : 'Summary',
                      style: TextStyle(fontSize: 12, color: grio.accentBlue),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              CategoryFilterBar(
                activeCategory: studio.activeCanvasCategory,
                onSelectCategory: notifier.setCanvasCategory,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (studio.isGenerating)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: notifier.cancelGeneration,
                        icon: const Icon(
                          Icons.stop_circle_outlined,
                          size: 16,
                          color: GrioColors.statusDanger,
                        ),
                        label: const Text('Stop Stream'),
                      ),
                    )
                  else
                    Expanded(
                      child: PopupMenuButton<String>(
                        enabled: studio.readyCardsCount > 0,
                        color: grio.elevated,
                        onSelected: (choice) {
                          if (choice == 'md') {
                            notifier.exportCampaign('md');
                          } else if (choice == 'txt') {
                            notifier.exportCampaign('txt');
                          } else if (choice == 'copy') {
                            notifier.copyAllReadyCards();
                          }
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: 'md',
                            child: Row(
                              children: [
                                Icon(Icons.code_rounded,
                                    size: 16, color: grio.accentBlue),
                                const SizedBox(width: 8),
                                const Text('Export Markdown (.md)'),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'txt',
                            child: Row(
                              children: [
                                Icon(Icons.description_outlined,
                                    size: 16, color: GrioColors.statusWarning),
                                SizedBox(width: 8),
                                Text('Export Plain Text (.txt)'),
                              ],
                            ),
                          ),
                          const PopupMenuDivider(),
                          const PopupMenuItem(
                            value: 'copy',
                            child: Row(
                              children: [
                                Icon(Icons.copy_all_rounded,
                                    size: 16, color: GrioColors.statusSuccess),
                                SizedBox(width: 8),
                                Text('Copy All to Clipboard'),
                              ],
                            ),
                          ),
                        ],
                        child: Container(
                          height: 42,
                          decoration: BoxDecoration(
                            color: grio.elevated,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: grio.borderSubtle),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.download_rounded,
                                size: 16,
                                color: studio.readyCardsCount > 0
                                    ? grio.accentBlue
                                    : grio.textTertiary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Export Campaign',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: studio.readyCardsCount > 0
                                      ? grio.textPrimary
                                      : grio.textTertiary,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 17,
                                color: grio.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),

        if (studio.isGenerating &&
            studio.connectionStatusMessage != null &&
            (studio.connectionPhase ==
                    StudioConnectionPhase.checkingConnectivity ||
                studio.connectionPhase == StudioConnectionPhase.wakingServer ||
                studio.connectionPhase == StudioConnectionPhase.retrying)) ...[
          const SizedBox(height: 12),
          InlineNoticeBanner(
            message: studio.connectionStatusMessage!,
            tone: NoticeTone.info,
          ),
        ],

        if (studio.noticeMessage != null) ...[
          const SizedBox(height: 12),
          InlineNoticeBanner(
            message: studio.noticeMessage!,
            tone: NoticeTone.info,
          ),
        ],

        if (studio.generationError != null) ...[
          const SizedBox(height: 12),
          InlineNoticeBanner(
            message: studio.generationError!,
            tone: NoticeTone.danger,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.end,
            children: [
              ElevatedButton.icon(
                onPressed: studio.isGenerating ? null : notifier.generate,
                icon: const Icon(Icons.refresh_rounded, size: 15),
                label: const Text('Retry Generation'),
              ),
              OutlinedButton.icon(
                onPressed: () => context.push(AppRoutes.settings),
                icon: const Icon(Icons.tune_rounded, size: 15),
                label: const Text('Configure Backend URL'),
              ),
            ],
          ),
        ],

        const SizedBox(height: 14),

        if (filteredIds.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: grio.surface.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: grio.borderSubtle),
            ),
            child: Text(
              'No cards in this category. Tap "All" to view all generated cards.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: grio.textSecondary),
            ),
          )
        else
          ResponsiveTwoColumnList(
            twoColumnBreakpoint: 720,
            children: [
              for (final platformId in filteredIds)
                if (studio.cards[platformId] case final card?)
                  CampaignCardWidget(
                    key: ValueKey('card_${platformId.apiKey}'),
                    card: card,
                    onUpdateContent: (text) =>
                        notifier.updateCardContent(platformId, text),
                    onRefine: (action) =>
                        notifier.refineCard(platformId, action),
                    onRetry: () => notifier.retryPlatform(platformId),
                    onOpenFullEditor: () =>
                        context.push(AppRoutes.cardEditorPath(platformId)),
                  ),
            ],
          ),
      ],
    );
  }
}

class _MobileTabButton extends StatelessWidget {
  const _MobileTabButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final grio = context.grio;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? grio.elevated : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? grio.borderHover : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? grio.textPrimary : grio.textSecondary,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? grio.textPrimary : grio.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturePill extends StatelessWidget {
  const _FeaturePill({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    final grio = context.grio;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: grio.elevated,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: grio.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(fontSize: 11.5, color: grio.textSecondary),
          ),
        ],
      ),
    );
  }
}
