import 'package:cabo/common/presentation/widgets/cabo_theme.dart';
import 'package:cabo/common/presentation/widgets/context_extensions.dart';
import 'package:flutter/material.dart';

/// Header of the running game tab: icon badge, title, a quiet line with the
/// played rounds and play time, the start time if known, and a chevron in a small circle.
class RunningGameTabHeader extends StatelessWidget {
  const RunningGameTabHeader({
    required this.details,
    this.startedAt,
    super.key,
  });

  final String details;
  final String? startedAt;

  static const double _chevronCircleSize = 28;

  @override
  Widget build(BuildContext context) {
    final Color foregroundColor = CaboTheme.m3Primary;

    return Row(
      children: <Widget>[
        _buildIconBadge(foregroundColor),
        const SizedBox(width: 12),
        Expanded(child: _buildTexts(context, foregroundColor)),
        const SizedBox(width: 8),
        _buildChevron(foregroundColor),
      ],
    );
  }

  Widget _buildIconBadge(Color color) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(Icons.history_rounded, size: 20, color: color),
    );
  }

  Widget _buildTexts(BuildContext context, Color color) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          context.l10n.mainMenuRunningGameTitle,
          style: textTheme.bodyLarge?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(details, style: _detailStyle(textTheme, color)),
        if (startedAt != null)
          Text(startedAt!, style: _detailStyle(textTheme, color)),
      ],
    );
  }

  TextStyle? _detailStyle(TextTheme textTheme, Color color) {
    return textTheme.labelSmall?.copyWith(
      color: color.withValues(alpha: 0.7),
      letterSpacing: 0.2,
    );
  }

  Widget _buildChevron(Color color) {
    return Container(
      width: _chevronCircleSize,
      height: _chevronCircleSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.12),
      ),
      child: Icon(Icons.chevron_right, size: 20, color: color),
    );
  }
}
