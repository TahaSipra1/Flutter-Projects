import 'package:flutter/material.dart';
import '../core/theme/grio_colors.dart';

enum NoticeTone { info, success, warning, danger }

/// Native inline feedback banner adhering to DESIGN.md (strictly zero 3rd-party toasts).
class InlineNoticeBanner extends StatelessWidget {
  const InlineNoticeBanner({
    super.key,
    required this.message,
    this.tone = NoticeTone.info,
    this.icon,
    this.onDismiss,
  });

  final String message;
  final NoticeTone tone;
  final IconData? icon;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final grio = context.grio;
    final Color color;
    final IconData defaultIcon;

    switch (tone) {
      case NoticeTone.success:
        color = GrioColors.statusSuccess;
        defaultIcon = Icons.check_circle_outline_rounded;
        break;
      case NoticeTone.warning:
        color = GrioColors.statusWarning;
        defaultIcon = Icons.warning_amber_rounded;
        break;
      case NoticeTone.danger:
        color = GrioColors.statusDanger;
        defaultIcon = Icons.error_outline_rounded;
        break;
      case NoticeTone.info:
        color = grio.accentBlue;
        defaultIcon = Icons.auto_awesome_rounded;
        break;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(icon ?? defaultIcon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
          ),
          if (onDismiss != null)
            InkWell(
              onTap: onDismiss,
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: Icon(Icons.close_rounded, size: 15, color: color),
              ),
            ),
        ],
      ),
    );
  }
}
