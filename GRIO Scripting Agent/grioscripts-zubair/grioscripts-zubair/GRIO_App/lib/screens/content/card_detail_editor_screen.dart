import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/platform_constants.dart';
import '../../core/theme/grio_colors.dart';
import '../../models/campaign_model.dart';
import '../../models/platform_config.dart';
import '../../models/refine_model.dart';
import '../../providers/studio_provider.dart';
import '../../widgets/audit_status_badge.dart';
import '../../widgets/inline_notice_banner.dart';
import '../../widgets/responsive_container.dart';

/// Full-screen distraction-free editor for a single platform card with all
/// 5 AI refinements, platform rules reference, audit logs, and manual save.
class CardDetailEditorScreen extends ConsumerStatefulWidget {
  const CardDetailEditorScreen({
    super.key,
    required this.platform,
  });

  final PlatformId platform;

  @override
  ConsumerState<CardDetailEditorScreen> createState() =>
      _CardDetailEditorScreenState();
}

class _CardDetailEditorScreenState
    extends ConsumerState<CardDetailEditorScreen> {
  late final TextEditingController _controller;
  bool _isCopied = false;
  Timer? _copyTimer;

  @override
  void initState() {
    super.initState();
    final initial = ref.read(studioProvider).cards[widget.platform]?.content ?? '';
    _controller = TextEditingController(text: initial);
  }

  @override
  void dispose() {
    _copyTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _copyText() async {
    if (_controller.text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: _controller.text));
    if (!mounted) return;
    setState(() => _isCopied = true);
    _copyTimer?.cancel();
    _copyTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isCopied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final grio = context.grio;
    final studio = ref.watch(studioProvider);
    final card = studio.cards[widget.platform];
    final cfg = PlatformConstants.configs[widget.platform]!;

    ref.listen<StudioState>(studioProvider, (_, next) {
      final updatedCard = next.cards[widget.platform];
      if (updatedCard != null && _controller.text != updatedCard.content) {
        _controller.text = updatedCard.content;
        _controller.selection =
            TextSelection.collapsed(offset: updatedCard.content.length);
      }
    });

    final charCount = _controller.text.length;
    final isOverLimit = cfg.charLimit != null && charCount > cfg.charLimit!;

    return Scaffold(
      backgroundColor: grio.canvas,
      appBar: AppBar(
        backgroundColor: grio.surface,
        title: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: cfg.brandColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${cfg.name} Editor',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        actions: [
          if (card?.cardId != null)
            IconButton(
              tooltip: 'Save changes',
              onPressed: () => ref
                  .read(studioProvider.notifier)
                  .persistCardContent(widget.platform),
              icon: Icon(
                card?.saveStatus == CardSaveStatus.saved
                    ? Icons.cloud_done_outlined
                    : Icons.save_outlined,
                color: grio.accentBlue,
              ),
            ),
          IconButton(
            tooltip: 'Copy script',
            onPressed: _copyText,
            icon: Icon(
              _isCopied ? Icons.check_rounded : Icons.copy_rounded,
              color: _isCopied ? GrioColors.statusSuccess : grio.textPrimary,
            ),
          ),
        ],
      ),
      body: card == null
          ? Center(
              child: Text(
                'No card loaded for ${cfg.name}.',
                style: TextStyle(color: grio.textSecondary),
              ),
            )
          : ResponsiveConstrainedBody(
              maxWidth: 920,
              child: ListView(
                padding: const EdgeInsets.all(16),
              children: [
                // Platform Rules Summary
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: grio.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: grio.borderSubtle),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            card.formatType,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: grio.accentBlue,
                            ),
                          ),
                          const Spacer(),
                          AuditStatusBadge(status: card.auditStatus),
                          const SizedBox(width: 8),
                          Text(
                            cfg.charLimit != null
                                ? '$charCount / ${cfg.charLimit} chars'
                                : '$charCount chars',
                            style: TextStyle(
                              fontSize: 11,
                              fontFamily: 'monospace',
                              color: isOverLimit
                                  ? GrioColors.statusDanger
                                  : grio.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        cfg.rulesSummary,
                        style: TextStyle(
                          fontSize: 12,
                          color: grio.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                if (card.lastActionFeedback != null) ...[
                  const SizedBox(height: 12),
                  InlineNoticeBanner(
                    message: card.lastActionFeedback!,
                    tone: NoticeTone.info,
                  ),
                ],

                const SizedBox(height: 14),

                // Main Editor
                TextField(
                  controller: _controller,
                  enabled: !card.isRefining,
                  minLines: 14,
                  maxLines: null,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.55,
                    color: grio.textPrimary,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Write or refine platform content...',
                  ),
                  onChanged: (val) => ref
                      .read(studioProvider.notifier)
                      .updateCardContent(widget.platform, val),
                ),

                const SizedBox(height: 16),
                Text(
                  'AI REFINEMENT ACTIONS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.7,
                    color: grio.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: RefineAction.values.map((action) {
                    return ActionChip(
                      avatar: card.isRefining &&
                              card.refiningAction == action.apiValue
                          ? SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: grio.accentBlue,
                              ),
                            )
                          : Icon(
                              _iconForAction(action),
                              size: 16,
                              color: grio.accentBlue,
                            ),
                      label: Text(action.label),
                      backgroundColor: grio.elevated,
                      side: BorderSide(color: grio.borderSubtle),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        color: grio.textPrimary,
                      ),
                      onPressed: card.isRefining
                          ? null
                          : () => ref
                              .read(studioProvider.notifier)
                              .refineCard(widget.platform, action),
                    );
                  }).toList(),
                ),

                if (card.auditLogs != null && card.auditLogs!.trim().isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Text(
                    'ANTI-SLOP & POLICY AUDIT TRACE',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.7,
                      color: grio.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: grio.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: grio.borderSubtle),
                    ),
                    child: SelectableText(
                      card.auditLogs!,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontFamily: 'monospace',
                        height: 1.45,
                        color: grio.textSecondary,
                      ),
                    ),
                  ),
                ],
              ],
              ),
            ),
    );
  }

  IconData _iconForAction(RefineAction action) {
    switch (action) {
      case RefineAction.punchierHook:
        return Icons.auto_awesome_rounded;
      case RefineAction.shorter:
        return Icons.content_cut_rounded;
      case RefineAction.casual:
        return Icons.chat_bubble_outline_rounded;
      case RefineAction.regenerate:
        return Icons.refresh_rounded;
      case RefineAction.deslop:
        return Icons.shield_outlined;
    }
  }
}
