import 'dart:async';

import 'package:cabo/common/presentation/widgets/cabo_theme.dart';
import 'package:cabo/common/presentation/widgets/context_extensions.dart';
import 'package:cabo/misc/utils/privacy_policy.dart';
import 'package:flutter/material.dart';

/// List entry that opens the privacy policy in the external browser.
class PrivacyPolicyTile extends StatelessWidget {
  const PrivacyPolicyTile({super.key});

  @override
  Widget build(BuildContext context) {
    // Cards in the app draw their own background, which would hide the ink
    // splash of a ListTile without its own Material.
    return Material(
      type: MaterialType.transparency,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(CaboTheme.cardRadius),
        ),
        leading: Icon(Icons.privacy_tip_outlined, color: CaboTheme.m3Primary),
        title: Text(
          context.l10n.privacyPolicyTitle,
          style: CaboTheme.bodyMediumStyle.copyWith(color: CaboTheme.onSurface),
        ),
        trailing: Icon(Icons.open_in_new, color: CaboTheme.onSurfaceVariant),
        onTap: () => unawaited(PrivacyPolicy.open()),
      ),
    );
  }
}
