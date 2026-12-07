import 'package:cabo/common/presentation/widgets/cabo_primary_button.dart';
import 'package:cabo/common/presentation/widgets/cabo_theme.dart';
import 'package:cabo/core/app_navigator/navigation_service.dart';
import 'package:cabo/core/app_service_locator.dart';
import 'package:flutter/material.dart';

/// Dialog with an icon, free content and a confirm and a cancel button.
/// Pops `true` on confirm and `false` on cancel.
class CaboChoiceDialog extends StatelessWidget {
  const CaboChoiceDialog({
    required this.icon,
    required this.content,
    required this.confirmLabel,
    required this.cancelLabel,
    this.isDestructive = false,
    super.key,
  });

  final IconData icon;
  final List<Widget> content;
  final String confirmLabel;
  final String cancelLabel;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: CaboTheme.surfaceContainerLowest,
      insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _DialogIcon(icon: icon, isDestructive: isDestructive),
            const SizedBox(height: 20),
            ...content,
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: CaboPrimaryButton(
                label: confirmLabel,
                isDestructive: isDestructive,
                onPressed: () => app<NavigationService>().pop(true),
              ),
            ),
            const SizedBox(height: 8),
            _CancelButton(label: cancelLabel),
          ],
        ),
      ),
    );
  }
}

class _DialogIcon extends StatelessWidget {
  const _DialogIcon({required this.icon, required this.isDestructive});

  final IconData icon;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: isDestructive
            ? CaboTheme.errorContainer
            : CaboTheme.primaryContainer,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: 32,
        color: isDestructive
            ? CaboTheme.onErrorContainer
            : CaboTheme.onPrimaryContainer,
      ),
    );
  }
}

class _CancelButton extends StatelessWidget {
  const _CancelButton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: () => app<NavigationService>().pop(false),
        style: TextButton.styleFrom(
          foregroundColor: CaboTheme.onSurfaceVariant,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(CaboTheme.cardRadius),
          ),
        ),
        child: Text(
          label,
          style: CaboTheme.labelLargeStyle.copyWith(
            color: CaboTheme.onSurfaceVariant,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
