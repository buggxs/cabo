import 'package:cabo/common/presentation/widgets/cabo_theme.dart';
import 'package:cabo/common/presentation/widgets/context_extensions.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Wraps a screen with text fields so the iOS keyboard can always be closed:
/// a tap outside the field dismisses it, and a "Done" bar sits on top of the
/// keyboard. The iOS number pad has no key to close itself, unlike Android,
/// where the system back button does it. While the keyboard is open, the
/// child is laid out above the bar, so scroll views bring the focused field
/// into sight. Other platforms get the child unchanged.
class KeyboardDoneArea extends StatelessWidget {
  const KeyboardDoneArea({required this.child, super.key});

  static const double _barHeight = kMinInteractiveDimension;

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
          _buildChildAboveBar(context, keyboardHeight, isKeyboardVisible),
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

  Widget _buildChildAboveBar(
    BuildContext context,
    double keyboardHeight,
    bool isKeyboardVisible,
  ) {
    // The wrapper chain must stay the same whether the keyboard is open or
    // not, otherwise Flutter rebuilds the child and drops its state and focus.
    // The keyboard is already taken into account by the padding, so the child
    // must not avoid it a second time. The colored box fills the freed space,
    // which stays visible through the translucent iOS 26 keyboard.
    final double bottomPadding = isKeyboardVisible
        ? keyboardHeight + _barHeight
        : 0;
    return ColoredBox(
      color: CaboTheme.scaffoldBackground,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomPadding),
        child: MediaQuery.removeViewInsets(
          context: context,
          removeBottom: true,
          child: child,
        ),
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
        height: KeyboardDoneArea._barHeight,
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: CaboTheme.outlineVariant)),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        // The bar has a fixed height that the screen above reserves, so the
        // label must not grow beyond it with large system text.
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.5,
          child: TextButton(
            onPressed: onDone,
            child: Text(
              context.l10n.keyboardDoneButton,
              maxLines: 1,
              style: CaboTheme.labelLargeStyle.copyWith(
                color: CaboTheme.m3Primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
