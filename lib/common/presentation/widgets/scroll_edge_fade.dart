import 'package:cabo/common/presentation/widgets/cabo_theme.dart';
import 'package:flutter/material.dart';

/// Fades its scrollable [child] out towards an edge as long as more content
/// lies beyond that edge, so scrollability is visible without interaction.
///
/// The fade masks the content's own transparency (works on top of the
/// background image of the classic design) and never absorbs taps. Only the
/// scrollable directly below this widget is observed, nested ones are ignored.
class ScrollEdgeFade extends StatefulWidget {
  const ScrollEdgeFade({super.key, required this.axis, required this.child});

  static const double fadeExtent = 24;

  final Axis axis;
  final Widget child;

  @override
  State<ScrollEdgeFade> createState() => _ScrollEdgeFadeState();
}

class _ScrollEdgeFadeState extends State<ScrollEdgeFade> {
  // Ignores sub-pixel leftovers, e.g. columns that share the width exactly.
  static const double _contentTolerance = 1;

  bool _hasContentBefore = false;
  bool _hasContentAfter = false;

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (ScrollMetricsNotification notification) =>
          _onMetrics(notification.metrics, notification.depth),
      child: NotificationListener<ScrollNotification>(
        onNotification: (ScrollNotification notification) =>
            _onMetrics(notification.metrics, notification.depth),
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: _createMask,
          child: widget.child,
        ),
      ),
    );
  }

  bool _onMetrics(ScrollMetrics metrics, int depth) {
    final bool isOwnScrollable = depth == 0 && metrics.axis == widget.axis;
    if (!isOwnScrollable) {
      return false;
    }
    final bool hasContentBefore = metrics.extentBefore > _contentTolerance;
    final bool hasContentAfter = metrics.extentAfter > _contentTolerance;
    if (hasContentBefore != _hasContentBefore ||
        hasContentAfter != _hasContentAfter) {
      setState(() {
        _hasContentBefore = hasContentBefore;
        _hasContentAfter = hasContentAfter;
      });
    }
    return false;
  }

  Shader _createMask(Rect bounds) {
    final bool isVertical = widget.axis == Axis.vertical;
    final double extent = isVertical ? bounds.height : bounds.width;
    final double fadeStop = extent > 0
        ? (ScrollEdgeFade.fadeExtent / extent).clamp(0, 0.5)
        : 0;

    return LinearGradient(
      begin: isVertical ? Alignment.topCenter : Alignment.centerLeft,
      end: isVertical ? Alignment.bottomCenter : Alignment.centerRight,
      colors: <Color>[
        _hasContentBefore ? Colors.transparent : CaboTheme.edgeFadeMask,
        CaboTheme.edgeFadeMask,
        CaboTheme.edgeFadeMask,
        _hasContentAfter ? Colors.transparent : CaboTheme.edgeFadeMask,
      ],
      stops: <double>[0, fadeStop, 1 - fadeStop, 1],
    ).createShader(bounds);
  }
}
