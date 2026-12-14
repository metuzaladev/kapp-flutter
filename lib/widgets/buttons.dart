import 'package:flutter/material.dart';

import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/text_styles.dart';
import 'kapp_icon.dart';

/// The button styles of the Figma component "Button" (plus `danger` for deleting the account).
enum ButtonStyleKind { primary, secondary, tertiary, apple, danger }

/// Figma "Button": 52 px high, rounded, full width by default.
///
/// * primary — brand colour, the main action of a screen
/// * secondary — soft tint, a second action
/// * tertiary — text only, a link-like action
/// * apple — "Sign in with Apple"
class KappButton extends StatelessWidget {
  const KappButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = ButtonStyleKind.primary,
    this.icon,
    this.trailingArrow = false,
    this.expand = true,
    this.small = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final ButtonStyleKind style;
  final String? icon;
  final bool trailingArrow;

  /// Full width (default) or as wide as the label.
  final bool expand;

  /// A narrower button for use inside cards ("Oleme siin", "Tulen"); still 48 px high.
  final bool small;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = onPressed != null;
    final (background, foreground) = switch (style) {
      ButtonStyleKind.primary => (enabled ? c.brand : c.border, enabled ? c.onBrand : c.muted),
      ButtonStyleKind.secondary => (c.soft, c.accent),
      ButtonStyleKind.tertiary => (Colors.transparent, c.accent),
      ButtonStyleKind.apple => (c.appleButton, c.onAppleButton),
      ButtonStyleKind.danger => (c.danger, c.onBrand),
    };
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[KappIcon(icon!, size: 20, color: foreground), const SizedBox(width: 8)],
        Flexible(
          child: Text(
            label,
            style: KappText.label.copyWith(color: foreground),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (trailingArrow) ...[const SizedBox(width: 12), KappIcon(KappIcons.arrowRight, size: 20, color: foreground)],
      ],
    );
    // A disabled button of any style is drawn faded, so it is clear that it cannot be used
    // (the primary style also turns grey above).
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: Opacity(
        opacity: enabled || style == ButtonStyleKind.primary ? 1 : 0.4,
        child: Material(
          color: background,
          shape: const StadiumBorder(),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onPressed,
            child: Container(
              height: small ? 48 : 52,
              padding: EdgeInsets.symmetric(horizontal: small ? KappSpace.s12 : KappSpace.s16),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

/// Text-only link, e.g. "Unustasid parooli?" or "Vaata kõiki →".
class KappLink extends StatelessWidget {
  const KappLink({super.key, required this.label, required this.onPressed, this.color, this.center = false});

  final String label;
  final VoidCallback? onPressed;
  final Color? color;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final text = Text(label, style: KappText.label.copyWith(color: color ?? context.colors.accent));
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: Padding(
          // 20 px of text + 2 × 14 px = 48 px, Android's minimum tap target height.
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: center ? Center(child: text) : text,
        ),
      ),
    );
  }
}

/// Figma "Icon Button": a round floating button with an icon.
/// `solid` uses the brand colour, otherwise it is white ("Glass") with a soft shadow.
class KappRoundButton extends StatelessWidget {
  const KappRoundButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.solid = false,
    this.size = 52,
    this.badge,
  });

  final String icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final bool solid;
  final double size;

  /// Small number in the corner, e.g. the count of active filters.
  final int? badge;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: tooltip,
      child: GestureDetector(
        onTap: onPressed,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: solid ? c.brand : c.surface,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: c.shadow, offset: const Offset(0, 6), blurRadius: 20)],
              ),
              alignment: Alignment.center,
              child: KappIcon(icon, size: 24, color: solid ? c.onBrand : c.accent),
            ),
            if (badge != null && badge! > 0)
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(color: c.brand, borderRadius: KappRadius.round),
                  child: Text(
                    '$badge',
                    style: KappText.caption.copyWith(color: c.onBrand, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The square back button in the top-left corner of a screen (48 × 48, white with a border).
/// 48 dp is Android's minimum tap target size.
class KappBackButton extends StatelessWidget {
  const KappBackButton({super.key, required this.onPressed, this.icon = KappIcons.arrowLeft});

  final VoidCallback onPressed;
  final String icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: MaterialLocalizations.of(context).backButtonTooltip,
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: const BorderRadius.all(Radius.circular(14)),
            border: Border.all(color: c.border),
          ),
          alignment: Alignment.center,
          child: KappIcon(icon, size: 20, color: c.text),
        ),
      ),
    );
  }
}
