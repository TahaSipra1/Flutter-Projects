import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/api_constants.dart';
import '../../core/constants/platform_constants.dart';
import '../../core/errors/app_exception.dart';
import '../../core/theme/grio_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/campaign_model.dart';
import '../../providers/service_providers.dart';
import '../../providers/studio_provider.dart';
import '../../routing/app_router.dart';
import '../../widgets/audit_status_badge.dart';
import '../../widgets/inline_notice_banner.dart';
import '../../widgets/responsive_container.dart';

/// Campaign Details & Inspection screen replacing the 480px slide-over drawer
/// from src/app/history/page.tsx with mobile-first navigation.
class CampaignDetailsScreen extends ConsumerStatefulWidget {
  const CampaignDetailsScreen({
    super.key,
    required this.campaignId,
  });

  final String campaignId;

  @override
  ConsumerState<CampaignDetailsScreen> createState() =>
      _CampaignDetailsScreenState();
}

class _CampaignDetailsScreenState extends ConsumerState<CampaignDetailsScreen> {
  CampaignModel? _campaign;
  bool _isLoading = true;
  String? _error;
  String? _copiedCardId;
  Timer? _copyTimer;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  @override
  void dispose() {
    _copyTimer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final fetched = await ref
          .read(campaignRepositoryProvider)
          .getCampaignById(widget.campaignId);
      if (!mounted) return;
      setState(() {
        _campaign = fetched;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = AppException.userFriendly(
          e,
          fallback: 'Unable to load campaign details. Please retry.',
        );
        _isLoading = false;
      });
    }
  }

  Future<void> _copyCard(String cardId, String content) async {
    if (content.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: content));
    if (!mounted) return;
    setState(() => _copiedCardId = cardId);
    _copyTimer?.cancel();
    _copyTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copiedCardId = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final grio = context.grio;
    final camp = _campaign;

    return Scaffold(
      backgroundColor: grio.canvas,
      appBar: AppBar(
        backgroundColor: grio.surface,
        title: const Text(
          'Campaign Inspection',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: grio.accentBlue))
          : _error != null
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      InlineNoticeBanner(
                        message: _error!,
                        tone: NoticeTone.danger,
                      ),
                      const SizedBox(height: 14),
                      OutlinedButton.icon(
                        onPressed: _load,
                        icon: const Icon(Icons.refresh_rounded, size: 17),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : camp == null
                  ? Center(
                      child: Text(
                        'Campaign not found.',
                        style: TextStyle(color: grio.textSecondary),
                      ),
                    )
                  : ResponsiveConstrainedBody(
                      maxWidth: 960,
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                      children: [
                        // Header metadata card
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
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: grio.elevated,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: grio.borderSubtle),
                                ),
                                child: Text(
                                  AngleOptionsData.shortLabelFor(
                                      camp.angleStyle),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: grio.textSecondary,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                camp.topic,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: grio.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(Icons.calendar_today_outlined,
                                      size: 13, color: grio.textTertiary),
                                  const SizedBox(width: 5),
                                  Text(
                                    DateFormatter.formatFull(camp.createdAt),
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontFamily: 'monospace',
                                      color: grio.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Icon(Icons.layers_outlined,
                                      size: 13, color: grio.textTertiary),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${camp.cards.length} Platforms',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontFamily: 'monospace',
                                      color: grio.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              if (camp.targetAudience != null &&
                                  camp.targetAudience!.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: grio.elevated,
                                    borderRadius: BorderRadius.circular(8),
                                    border:
                                        Border.all(color: grio.borderSubtle),
                                  ),
                                  child: RichText(
                                    text: TextSpan(
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: grio.textSecondary),
                                      children: [
                                        TextSpan(
                                          text: 'Target Audience: ',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            color: grio.textPrimary,
                                          ),
                                        ),
                                        TextSpan(text: camp.targetAudience!),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 14),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    ref
                                        .read(studioProvider.notifier)
                                        .hydrateCampaignModel(camp);
                                    context.go(AppRoutes.studio);
                                  },
                                  icon: const Icon(Icons.bolt_rounded, size: 18),
                                  label: const Text('Open in Studio Workspace'),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Generated Script Cards (${camp.cards.length})',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: grio.textSecondary,
                              ),
                            ),
                            Text(
                              '1-Click Copy Ready',
                              style: TextStyle(
                                  fontSize: 11, color: grio.textTertiary),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (camp.cards.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: grio.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: grio.borderSubtle),
                            ),
                            child: Column(
                              children: [
                                Icon(Icons.article_outlined,
                                    size: 32, color: grio.textTertiary),
                                const SizedBox(height: 8),
                                Text(
                                  'No generated script cards are stored for this campaign yet.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: grio.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          ...camp.cards.map((card) {
                          final cfg =
                              PlatformConstants.configForApiKey(card.platform);
                          final content = card.effectiveContent;
                          final isCopied = _copiedCardId == card.id;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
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
                                    children: [
                                      Container(
                                        width: 9,
                                        height: 9,
                                        decoration: BoxDecoration(
                                          color:
                                              cfg?.brandColor ?? Colors.white,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          cfg?.name ?? card.platform,
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w600,
                                            color: grio.textPrimary,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '${card.charCount > 0 ? card.charCount : content.length} chars',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontFamily: 'monospace',
                                          color: grio.textTertiary,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      AuditStatusBadge(
                                        status: card.auditStatus,
                                        compact: true,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Container(
                                    width: double.infinity,
                                    constraints:
                                        const BoxConstraints(maxHeight: 220),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: grio.elevated.withValues(alpha: 0.7),
                                      borderRadius: BorderRadius.circular(10),
                                      border:
                                          Border.all(color: grio.borderSubtle),
                                    ),
                                    child: SingleChildScrollView(
                                      child: SelectableText(
                                        content,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          height: 1.5,
                                          color: grio.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: ElevatedButton.icon(
                                      onPressed: () =>
                                          _copyCard(card.id, content),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: isCopied
                                            ? GrioColors.statusSuccess
                                            : grio.elevated,
                                        foregroundColor: isCopied
                                            ? Colors.black
                                            : grio.textPrimary,
                                        side: BorderSide(
                                          color: isCopied
                                              ? GrioColors.statusSuccess
                                              : grio.borderSubtle,
                                        ),
                                      ),
                                      icon: Icon(
                                        isCopied
                                            ? Icons.check_rounded
                                            : Icons.copy_rounded,
                                        size: 15,
                                      ),
                                      label: Text(
                                        isCopied
                                            ? 'Copied to Clipboard!'
                                            : 'Copy Script',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                    ),
    );
  }
}
