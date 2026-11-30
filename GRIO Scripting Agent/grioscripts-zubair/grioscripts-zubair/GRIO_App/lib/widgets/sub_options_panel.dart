import 'package:flutter/material.dart';
import '../core/theme/grio_colors.dart';
import '../models/platform_config.dart';

/// Dynamic contextual sub-options panel matching StudioControls.tsx and Python agent options.
class SubOptionsPanel extends StatefulWidget {
  const SubOptionsPanel({
    super.key,
    required this.selectedPlatforms,
    required this.subOptions,
    required this.onUpdate,
  });

  final List<PlatformId> selectedPlatforms;
  final SubOptionsState subOptions;
  final ValueChanged<SubOptionsState> onUpdate;

  @override
  State<SubOptionsPanel> createState() => _SubOptionsPanelState();
}

class _SubOptionsPanelState extends State<SubOptionsPanel> {
  bool _isExpanded = true;
  late final TextEditingController _subredditController;

  @override
  void initState() {
    super.initState();
    _subredditController =
        TextEditingController(text: widget.subOptions.redditSubreddit);
  }

  @override
  void didUpdateWidget(covariant SubOptionsPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.subOptions.redditSubreddit !=
            widget.subOptions.redditSubreddit &&
        _subredditController.text != widget.subOptions.redditSubreddit) {
      _subredditController.text = widget.subOptions.redditSubreddit;
    }
  }

  @override
  void dispose() {
    _subredditController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final grio = context.grio;
    final hasReddit = widget.selectedPlatforms.contains(PlatformId.reddit);
    final hasX = widget.selectedPlatforms.contains(PlatformId.x);
    final hasYouTube = widget.selectedPlatforms.contains(PlatformId.youtube);
    final hasInstagram = widget.selectedPlatforms.contains(PlatformId.instagram);
    final hasThreads = widget.selectedPlatforms.contains(PlatformId.threads);
    final hasTikTok = widget.selectedPlatforms.contains(PlatformId.tiktok);
    final hasIndieHackers =
        widget.selectedPlatforms.contains(PlatformId.indieHackers);
    final hasHackerNews =
        widget.selectedPlatforms.contains(PlatformId.hackerNews);

    final hasAny = hasReddit ||
        hasX ||
        hasYouTube ||
        hasInstagram ||
        hasThreads ||
        hasTikTok ||
        hasIndieHackers ||
        hasHackerNews;

    if (!hasAny) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: grio.elevated.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: grio.borderSubtle),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Icon(Icons.layers_outlined, size: 16, color: grio.accentBlue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Platform Contextual Options',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: grio.textPrimary,
                      ),
                    ),
                  ),
                  Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: grio.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          if (_isExpanded) ...[
            Divider(height: 1, color: grio.borderSubtle.withValues(alpha: 0.7)),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hasReddit) ...[
                    _OptionLabel(
                      dotColor: GrioColors.reddit,
                      label: 'Reddit Target & Mode',
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _subredditController,
                            style: TextStyle(
                              fontSize: 12,
                              color: grio.textPrimary,
                            ),
                            decoration: const InputDecoration(
                              hintText: 'e.g. r/SaaS, r/startups',
                              isDense: true,
                            ),
                            onChanged: (val) => widget.onUpdate(
                              widget.subOptions.copyWith(redditSubreddit: val),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _TogglePill(
                          label: widget.subOptions.redditMode == 'profile'
                              ? 'Profile (u/)'
                              : 'Subreddit (r/)',
                          active: widget.subOptions.redditMode == 'subreddit',
                          activeColor: GrioColors.reddit,
                          onTap: () => widget.onUpdate(
                            widget.subOptions.copyWith(
                              redditMode:
                                  widget.subOptions.redditMode == 'subreddit'
                                      ? 'profile'
                                      : 'subreddit',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (hasX)
                    _SwitchRow(
                      dotColor: GrioColors.xTwitter,
                      label: 'X Format',
                      valueLabel: widget.subOptions.xIsThread
                          ? 'Multi-Post Thread'
                          : 'Single Tweet',
                      active: widget.subOptions.xIsThread,
                      onTap: () => widget.onUpdate(
                        widget.subOptions
                            .copyWith(xIsThread: !widget.subOptions.xIsThread),
                      ),
                    ),
                  if (hasYouTube)
                    _SwitchRow(
                      dotColor: GrioColors.youtube,
                      label: 'YouTube Script',
                      valueLabel: widget.subOptions.youtubeIsShort
                          ? 'Shorts (<60s)'
                          : 'Long-Form',
                      active: widget.subOptions.youtubeIsShort,
                      onTap: () => widget.onUpdate(
                        widget.subOptions.copyWith(
                            youtubeIsShort: !widget.subOptions.youtubeIsShort),
                      ),
                    ),
                  if (hasInstagram)
                    _SwitchRow(
                      dotColor: GrioColors.instagram,
                      label: 'Instagram Style',
                      valueLabel: widget.subOptions.instagramMode == 'carousel'
                          ? 'Carousel Blueprint'
                          : 'Reel Script',
                      active: widget.subOptions.instagramMode == 'carousel',
                      activeColor: GrioColors.instagram,
                      onTap: () => widget.onUpdate(
                        widget.subOptions.copyWith(
                          instagramMode:
                              widget.subOptions.instagramMode == 'reel'
                                  ? 'carousel'
                                  : 'reel',
                        ),
                      ),
                    ),
                  if (hasTikTok)
                    _SwitchRow(
                      dotColor: GrioColors.tiktok,
                      label: 'TikTok Format',
                      valueLabel: widget.subOptions.tiktokIsShort
                          ? 'Short (<60s)'
                          : 'Extended',
                      active: widget.subOptions.tiktokIsShort,
                      activeColor: GrioColors.tiktok,
                      onTap: () => widget.onUpdate(
                        widget.subOptions.copyWith(
                            tiktokIsShort: !widget.subOptions.tiktokIsShort),
                      ),
                    ),
                  if (hasThreads)
                    _SwitchRow(
                      dotColor: GrioColors.threads,
                      label: 'Threads Format',
                      valueLabel: widget.subOptions.threadsIsThread
                          ? 'Thread'
                          : 'Single Post',
                      active: widget.subOptions.threadsIsThread,
                      onTap: () => widget.onUpdate(
                        widget.subOptions.copyWith(
                            threadsIsThread:
                                !widget.subOptions.threadsIsThread),
                      ),
                    ),
                  if (hasIndieHackers)
                    _SwitchRow(
                      dotColor: GrioColors.indieHackers,
                      label: 'Indie Hackers',
                      valueLabel: _ihLabel(widget.subOptions.indieHackersMode),
                      active: true,
                      activeColor: GrioColors.indieHackers,
                      onTap: () {
                        final next =
                            switch (widget.subOptions.indieHackersMode) {
                          'milestone' => 'experiment',
                          'experiment' => 'ask_ih',
                          _ => 'milestone',
                        };
                        widget.onUpdate(
                          widget.subOptions.copyWith(indieHackersMode: next),
                        );
                      },
                    ),
                  if (hasHackerNews)
                    _SwitchRow(
                      dotColor: GrioColors.hackerNews,
                      label: 'Hacker News',
                      valueLabel: widget.subOptions.hackerNewsMode == 'show_hn'
                          ? 'Show HN'
                          : 'Tech Brief',
                      active: widget.subOptions.hackerNewsMode == 'show_hn',
                      activeColor: GrioColors.hackerNews,
                      onTap: () => widget.onUpdate(
                        widget.subOptions.copyWith(
                          hackerNewsMode:
                              widget.subOptions.hackerNewsMode == 'show_hn'
                                  ? 'standard'
                                  : 'show_hn',
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _ihLabel(String mode) {
    switch (mode) {
      case 'experiment':
        return 'Experiment';
      case 'ask_ih':
        return 'Ask IH';
      default:
        return 'Milestone';
    }
  }
}

class _OptionLabel extends StatelessWidget {
  const _OptionLabel({required this.dotColor, required this.label});

  final Color dotColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    final grio = context.grio;
    final resolvedDot = GrioColors.adaptiveBrandColor(
      dotColor,
      Theme.of(context).brightness,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: resolvedDot, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: grio.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.dotColor,
    required this.label,
    required this.valueLabel,
    required this.active,
    required this.onTap,
    this.activeColor,
  });

  final Color dotColor;
  final String label;
  final String valueLabel;
  final bool active;
  final VoidCallback onTap;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: _OptionLabel(dotColor: dotColor, label: label)),
          const SizedBox(width: 8),
          _TogglePill(
            label: valueLabel,
            active: active,
            activeColor: activeColor,
            onTap: onTap,
          ),
        ],
      ),
    );
  }
}

class _TogglePill extends StatelessWidget {
  const _TogglePill({
    required this.label,
    required this.active,
    required this.onTap,
    this.activeColor,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    final grio = context.grio;
    final tint = activeColor ?? grio.accentBlue;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active ? tint.withValues(alpha: 0.16) : grio.elevated,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: active ? tint.withValues(alpha: 0.45) : grio.borderSubtle,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: active ? tint : grio.textSecondary,
          ),
        ),
      ),
    );
  }
}
