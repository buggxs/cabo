import 'dart:async';

import 'package:cabo/common/presentation/widgets/cabo_theme.dart';
import 'package:cabo/common/presentation/widgets/context_extensions.dart';
import 'package:cabo/misc/utils/privacy_policy.dart';
import 'package:flutter/material.dart';

/// Tells the user that feedback becomes a public GitHub issue, with a link to
/// the privacy policy.
class FeedbackPrivacyNotice extends StatelessWidget {
  const FeedbackPrivacyNotice({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            context.l10n.aboutScreenFeedbackPrivacyNotice,
            style: CaboTheme.labelSmallStyle.copyWith(
              color: CaboTheme.onSurfaceVariant,
            ),
          ),
          TextButton(
            onPressed: () => unawaited(PrivacyPolicy.open()),
            style: TextButton.styleFrom(
              foregroundColor: CaboTheme.m3Primary,
              padding: EdgeInsets.zero,
            ),
            child: Text(
              context.l10n.privacyPolicyTitle,
              style: CaboTheme.labelSmallStyle.copyWith(
                color: CaboTheme.m3Primary,
                decoration: TextDecoration.underline,
                decorationColor: CaboTheme.m3Primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
