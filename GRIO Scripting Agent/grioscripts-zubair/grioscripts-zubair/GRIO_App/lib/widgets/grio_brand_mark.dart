import 'package:flutter/material.dart';
import '../core/theme/grio_colors.dart';

/// Shared GRIO Studio logo badge backed by the bundled launcher asset
/// with a graceful vector fallback.
class GrioBrandMark extends StatelessWidget {
  const GrioBrandMark({
    super.key,
    this.size = 36,
    this.borderRadius = 10,
  });

  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final grio = context.grio;
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.asset(
        'assets/images/grio_logo.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: grio.accentBlueSubtle,
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                color: grio.accentBlue.withValues(alpha: 0.4),
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              'G',
              style: TextStyle(
                color: grio.accentBlue,
                fontWeight: FontWeight.w800,
                fontSize: size * 0.46,
              ),
            ),
          );
        },
      ),
    );
  }
}
