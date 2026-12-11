import 'package:cabo/common/presentation/widgets/cabo_primary_button.dart';
import 'package:cabo/common/presentation/widgets/cabo_theme.dart';
import 'package:cabo/components/auth/widgets/apple_sign_in_button.dart';
import 'package:cabo/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cabo/common/presentation/widgets/context_extensions.dart';

class AuthProviderChoice extends StatelessWidget {
  const AuthProviderChoice({
    required this.onApplePressed,
    required this.onGooglePressed,
    required this.onEmailPressed,
    super.key,
  });

  final VoidCallback? onApplePressed;
  final VoidCallback? onGooglePressed;
  final VoidCallback? onEmailPressed;

  // Apple requires its sign-in next to Google's on iOS only (guideline 4.8).
  bool get _canSignInWithApple => defaultTargetPlatform == TargetPlatform.iOS;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    return Column(
      children: <Widget>[
        if (_canSignInWithApple) ...<Widget>[
          AppleSignInButton(onPressed: onApplePressed),
          const SizedBox(height: 12),
        ],
        CaboPrimaryButton(
          label: l10n.authScreenSignInWithGoogle,
          onPressed: onGooglePressed,
          leading: SvgPicture.asset(
            'assets/images/google_logo.svg',
            height: 24,
            width: 24,
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: onEmailPressed,
          icon: Icon(Icons.mail_outline, color: CaboTheme.m3Primary),
          label: Text(l10n.authScreenSignInWithEmail),
        ),
      ],
    );
  }
}
