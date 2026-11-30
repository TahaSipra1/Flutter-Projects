import 'package:flutter/material.dart';
import '../core/theme/grio_theme.dart';

/// Constrains scrollable page content to a clean max width on large tablets
/// and Windows desktop monitors while keeping full width on mobile phones.
class ResponsiveConstrainedBody extends StatelessWidget {
  const ResponsiveConstrainedBody({
    super.key,
    required this.child,
    this.maxWidth = GrioBreakpoints.maxContentWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Renders a responsive 1-column list on narrow viewports or a 2-column
/// row-paired grid above [twoColumnBreakpoint] without height clipping.
class ResponsiveTwoColumnList extends StatelessWidget {
  const ResponsiveTwoColumnList({
    super.key,
    required this.children,
    this.twoColumnBreakpoint = 780,
    this.horizontalSpacing = 14,
    this.verticalSpacing = 14,
  });

  final List<Widget> children;
  final double twoColumnBreakpoint;
  final double horizontalSpacing;
  final double verticalSpacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useTwoColumns = constraints.maxWidth >= twoColumnBreakpoint;
        if (!useTwoColumns) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                children[i],
                if (i < children.length - 1) SizedBox(height: verticalSpacing),
              ],
            ],
          );
        }

        final rows = <Widget>[];
        for (var i = 0; i < children.length; i += 2) {
          final hasSecond = i + 1 < children.length;
          rows.add(
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: children[i]),
                SizedBox(width: horizontalSpacing),
                Expanded(
                  child: hasSecond ? children[i + 1] : const SizedBox.shrink(),
                ),
              ],
            ),
          );
          if (i + 2 < children.length) {
            rows.add(SizedBox(height: verticalSpacing));
          }
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}
