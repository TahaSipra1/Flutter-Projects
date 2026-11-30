import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/constants/platform_constants.dart';
import '../core/theme/grio_colors.dart';
import '../models/campaign_model.dart';
import '../models/platform_config.dart';
import '../models/refine_model.dart';
import 'audit_status_badge.dart';
import 'inline_notice_banner.dart';

/// Multi-state progressive platform card matching src/components/studio/CampaignCard.tsx:
/// 1. Skeleton generating state (animated shimmer)
/// 2. Error state with Retry Platform button
/// 3. Rendered Ready state with inline editable TextField, debounced auto-save indicator,
///    AI quick refinement actions (Punchier Hook, Make Shorter, Casual, Regenerate, De-Slop),
///    and 1-Click Copy with 2-second green checkmark transition.
class CampaignCardWidget extends StatefulWidget {
  const CampaignCardWidget({
    super.key,
    required this.card,
    required this.onUpdateContent,
    required this.onRefine,
    this.onRetry,
    this.onOpenFullEditor,
  });

  final StudioCardState card;
  final ValueChanged<String> onUpdateContent;
  final ValueChanged<RefineAction> onRefine;
  final VoidCallback? onRetry;
  final VoidCallback? onOpenFullEditor;

  @override
  State<CampaignCardWidget> createState() => _CampaignCardWidgetState();
}

class _CampaignCardWidgetState extends State<CampaignCardWidget>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  late final AnimationController _shimmerController;
  bool _isCopied = false;
  Timer? _copyTimer;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.card.content);
    _focusNode = FocusNode();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant CampaignCardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.card.content != oldWidget.card.content &&
        _controller.text != widget.card.content) {
      _controller.text = widget.card.content;
      _controller.selection = TextSelection.collapsed(
        offset: widget.card.content.length,
      );
    }
  }

  @override
  void dispose() {
    _copyTimer?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  Future<void> _handleCopy() async {
    final text = _controller.text;
    if (text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    setState(() => _isCopied = true);
    _copyTimer?.cancel();
    _copyTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isCopied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cfg = PlatformConstants.configs[widget.card.platform];

    if (widget.card.status == CardLifecycleStatus.skeleton) {
      return _buildSkeletonCard(context, cfg);
    }

    if (widget.card.status == CardLifecycleStatus.error) {
      return _buildErrorCard(context, cfg);
    }

    return _buildReadyCard(context, cfg);
  }

  Widget _buildSkeletonCard(BuildContext context, PlatformConfig? cfg) {
    final grio = context.grio;
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, _) {
        final pulseColor = Color.lerp(
          grio.elevated,
          grio.borderSubtle,
          _shimmerController.value,
        )!;
        return Container(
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
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: cfg != null
                          ? GrioColors.adaptiveBrandColor(
                              cfg.brandColor,
                              Theme.of(context).brightness,
                            )
                          : grio.accentBlue,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      cfg?.name ?? widget.card.platform.apiKey,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: grio.textPrimary,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: grio.elevated,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: grio.borderSubtle),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 11,
                          height: 11,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.8,
                            color: grio.accentBlue,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Streaming...',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: grio.accentBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Divider(height: 1, color: grio.borderSubtle),
              const SizedBox(height: 14),
              for (final widthFactor in [0.95, 1.0, 0.82, 0.72, 0.60])
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: FractionallySizedBox(
                    widthFactor: widthFactor,
                    child: Container(
                      height: 12,
                      decoration: BoxDecoration(
                        color: pulseColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildErrorCard(BuildContext context, PlatformConfig? cfg) {
    final grio = context.grio;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: grio.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: GrioColors.statusDanger.withValues(alpha: 0.75),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: cfg != null
                      ? GrioColors.adaptiveBrandColor(
                          cfg.brandColor,
                          Theme.of(context).brightness,
                        )
                      : GrioColors.statusDanger,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  cfg?.name ?? widget.card.platform.apiKey,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: grio.textPrimary,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: GrioColors.statusDanger.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: GrioColors.statusDanger.withValues(alpha: 0.35),
                  ),
                ),
                child: const Text(
                  'Generation Failed',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: GrioColors.statusDanger,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          InlineNoticeBanner(
            message: widget.card.error ??
                'The platform generator timed out or rejected parameters.',
            tone: NoticeTone.danger,
          ),
          if (widget.onRetry != null) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: widget.onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Retry Platform'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildReadyCard(BuildContext context, PlatformConfig? cfg) {
    final grio = context.grio;
    final charCount = _controller.text.length;
    final charLimit = cfg?.charLimit;
    final isOverLimit = charLimit != null && charCount > charLimit;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: grio.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: grio.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: cfg != null
                      ? GrioColors.adaptiveBrandColor(
                          cfg.brandColor,
                          Theme.of(context).brightness,
                        )
                      : grio.accentBlue,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        cfg?.name ?? widget.card.platform.apiKey,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: grio.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: grio.elevated,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: grio.borderSubtle),
                      ),
                      child: Text(
                        widget.card.formatType,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: grio.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.onOpenFullEditor != null)
                IconButton(
                  tooltip: 'Open full-screen editor',
                  visualDensity: VisualDensity.compact,
                  onPressed: widget.onOpenFullEditor,
                  icon: Icon(
                    Icons.open_in_full_rounded,
                    size: 16,
                    color: grio.textSecondary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          // Status Metadata Bar
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: isOverLimit
                      ? GrioColors.statusDanger.withValues(alpha: 0.14)
                      : grio.elevated,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isOverLimit
                        ? GrioColors.statusDanger.withValues(alpha: 0.4)
                        : grio.borderSubtle,
                  ),
                ),
                child: Text(
                  charLimit != null
                      ? '$charCount / $charLimit chars'
                      : '$charCount chars',
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: 'monospace',
                    fontWeight:
                        isOverLimit ? FontWeight.w700 : FontWeight.w500,
                    color: isOverLimit
                        ? GrioColors.statusDanger
                        : grio.textSecondary,
                  ),
                ),
              ),
              AuditStatusBadge(status: widget.card.auditStatus),
              _buildSaveStatusChip(context),
            ],
          ),

          if (widget.card.lastActionFeedback != null) ...[
            const SizedBox(height: 10),
            InlineNoticeBanner(
              message: widget.card.lastActionFeedback!,
              tone: NoticeTone.info,
            ),
          ],

          const SizedBox(height: 12),

          // Editable Content Area with AI Refinement Overlay
          Stack(
            children: [
              TextField(
                controller: _controller,
                focusNode: _focusNode,
                enabled: !widget.card.isRefining,
                minLines: 6,
                maxLines: 12,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: grio.textPrimary,
                ),
                decoration: const InputDecoration(
                  hintText: 'Platform script content...',
                ),
                onChanged: widget.onUpdateContent,
              ),
              if (widget.card.isRefining)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: grio.surface.withValues(alpha: 0.88),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: grio.accentBlue.withValues(alpha: 0.45),
                      ),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: grio.elevated,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: grio.accentBlue.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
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
                                _refiningLabel(widget.card.refiningAction),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: grio.accentBlue,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Applying platform constraints & anti-slop rules',
                          style: TextStyle(
                            fontSize: 11,
                            color: grio.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Markdown supported',
                style: TextStyle(fontSize: 10.5, color: grio.textTertiary),
              ),
              Text(
                widget.card.saveStatus == CardSaveStatus.error
                    ? 'Auto-save failed'
                    : widget.card.saveStatus == CardSaveStatus.saved
                        ? 'All edits saved'
                        : 'All edits preserved',
                style: TextStyle(
                  fontSize: 10.5,
                  color: widget.card.saveStatus == CardSaveStatus.error
                      ? GrioColors.statusDanger
                      : grio.textTertiary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          Divider(height: 1, color: grio.borderSubtle.withValues(alpha: 0.7)),
          const SizedBox(height: 10),

          // Action Row: Quick AI Refinements + 1-Click Copy
          Wrap(
            spacing: 6,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _RefineChipButton(
                icon: Icons.auto_awesome_rounded,
                iconColor: grio.accentBlue,
                label: 'Punchier Hook',
                disabled: widget.card.isRefining,
                onTap: () => widget.onRefine(RefineAction.punchierHook),
              ),
              _RefineChipButton(
                icon: Icons.content_cut_rounded,
                iconColor: GrioColors.statusWarning,
                label: 'Make Shorter',
                disabled: widget.card.isRefining,
                onTap: () => widget.onRefine(RefineAction.shorter),
              ),
              _RefineChipButton(
                icon: Icons.shield_outlined,
                iconColor: GrioColors.statusSuccess,
                label: 'De-Slop',
                disabled: widget.card.isRefining,
                onTap: () => widget.onRefine(RefineAction.deslop),
              ),
              _RefineChipButton(
                icon: Icons.chat_bubble_outline_rounded,
                iconColor: grio.textSecondary,
                label: 'Casual',
                disabled: widget.card.isRefining,
                onTap: () => widget.onRefine(RefineAction.casual),
              ),
              _RefineChipButton(
                icon: Icons.refresh_rounded,
                iconColor: grio.accentBlue,
                label: 'Regenerate',
                disabled: widget.card.isRefining,
                onTap: () => widget.onRefine(RefineAction.regenerate),
              ),
            ],
          ),

          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              child: ElevatedButton.icon(
                onPressed: _handleCopy,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      _isCopied ? GrioColors.statusSuccess : grio.elevated,
                  foregroundColor: _isCopied ? Colors.black : grio.textPrimary,
                  side: BorderSide(
                    color: _isCopied
                        ? GrioColors.statusSuccess
                        : grio.borderSubtle,
                  ),
                ),
                icon: Icon(
                  _isCopied ? Icons.check_rounded : Icons.copy_rounded,
                  size: 16,
                ),
                label: Text(_isCopied ? 'Copied!' : 'Copy Script'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveStatusChip(BuildContext context) {
    final grio = context.grio;
    switch (widget.card.saveStatus) {
      case CardSaveStatus.saving:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(
            color: grio.elevated,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: grio.borderSubtle),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 10,
                height: 10,
                child: CircularProgressIndicator(
                  strokeWidth: 1.5,
                  color: grio.accentBlue,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                'Saving...',
                style: TextStyle(fontSize: 10, color: grio.textSecondary),
              ),
            ],
          ),
        );
      case CardSaveStatus.saved:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(
            color: grio.elevated,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: grio.borderSubtle),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_rounded, size: 11, color: grio.textSecondary),
              const SizedBox(width: 4),
              Text(
                'Saved',
                style: TextStyle(fontSize: 10, color: grio.textSecondary),
              ),
            ],
          ),
        );
      case CardSaveStatus.error:
      case CardSaveStatus.idle:
        return const SizedBox.shrink();
    }
  }

  String _refiningLabel(String? action) {
    switch (action) {
      case 'punchier_hook':
        return 'Refining hook with AI...';
      case 'shorter':
        return 'Condensing length with AI...';
      case 'casual':
        return 'Shifting to casual tone...';
      case 'regenerate':
        return 'Regenerating fresh draft...';
      case 'deslop':
      default:
        return 'Scrubbing slop clichés with AI...';
    }
  }
}

class _RefineChipButton extends StatelessWidget {
  const _RefineChipButton({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.disabled,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final bool disabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final grio = context.grio;
    return InkWell(
      onTap: disabled ? null : onTap,
      borderRadius: BorderRadius.circular(8),
      child: Opacity(
        opacity: disabled ? 0.5 : 1.0,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: grio.elevated,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: grio.borderSubtle),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13, color: iconColor),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: grio.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
