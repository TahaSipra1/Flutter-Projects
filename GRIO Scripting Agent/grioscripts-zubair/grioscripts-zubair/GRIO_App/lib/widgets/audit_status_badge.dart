import 'package:flutter/material.dart';
import '../core/theme/grio_colors.dart';
import '../models/campaign_model.dart';

/// Renders PASSED / CLEANSED (REMEDIATED) / WARN badge matching CampaignCard.tsx.
class AuditStatusBadge extends StatelessWidget {
  const AuditStatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  final AuditStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final grio = context.grio;
    final Color color;
    final IconData icon;
    final String label;

    switch (status) {
      case AuditStatus.passed:
        color = GrioColors.statusSuccess;
        icon = Icons.verified_user_outlined;
        label = 'PASSED';
        break;
      case AuditStatus.remediated:
        color = grio.accentBlue;
        icon = Icons.check_circle_outline_rounded;
        label = 'CLEANSED';
        break;
      case AuditStatus.warn:
        color = GrioColors.statusWarning;
        icon = Icons.warning_amber_rounded;
        label = 'WARN';
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 11 : 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: compact ? 9.5 : 10.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
