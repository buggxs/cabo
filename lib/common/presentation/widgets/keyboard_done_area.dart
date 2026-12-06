import 'package:cabo/common/presentation/widgets/cabo_theme.dart';
import 'package:cabo/common/presentation/widgets/context_extensions.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Wraps a screen with text fields so the iOS keyboard can always be closed:
/// a tap outside the field dismisses it, and a "Done" bar sits on top of the
/// keyboard. The iOS number pad has no key to close itself, unlike Android,
/// where the system back button does it. Other platforms get the child
/// unchanged.
class KeyboardDoneArea extends StatelessWidget {
  const KeyboardDoneArea({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (defaultTargetPlatform != TargetPlatform.iOS) {
      return child;
    }
    final double keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;
    final bool isKeyboardVisible = keyboardHeight > 0;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: _dismissKeyboard,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          child,
          if (isKeyboardVisible)
            Positioned(
              left: 0,
              right: 0,
              bottom: keyboardHeight,
              child: const _KeyboardDoneBar(onDone: _dismissKeyboard),
            ),
        ],
      ),
    );
  }

  static void _dismissKeyboard() {
    FocusManager.instance.primaryFocus?.unfocus();
  }
}

class _KeyboardDoneBar extends StatelessWidget {
  const _KeyboardDoneBar({required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: CaboTheme.surfaceContainerHigh,
      child: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: CaboTheme.outlineVariant)),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: TextButton(
          onPressed: onDone,
          child: Text(
            context.l10n.keyboardDoneButton,
            style: CaboTheme.labelLargeStyle.copyWith(
              color: CaboTheme.m3Primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
