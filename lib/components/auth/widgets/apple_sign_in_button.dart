import 'package:cabo/common/presentation/widgets/cabo_theme.dart';
import 'package:cabo/common/presentation/widgets/context_extensions.dart';
import 'package:flutter/material.dart';

/// "Sign in with Apple" in Apple's black button style: logo and title
/// centered, system font, same height and radius as the other providers.
class AppleSignInButton extends StatelessWidget {
  const AppleSignInButton({required this.onPressed, super.key});

  static const double _logoSize = 22;
  static const double _height = 52;

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: CaboTheme.appleSignInBackground,
      borderRadius: BorderRadius.circular(CaboTheme.cardRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          height: _height,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(
                Icons.apple,
                size: _logoSize,
                color: CaboTheme.onAppleSignIn,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  context.l10n.authScreenSignInWithApple,
                  overflow: TextOverflow.ellipsis,
                  style: CaboTheme.appleSignInLabelStyle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
