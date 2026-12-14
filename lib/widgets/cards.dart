import 'package:flutter/material.dart';

import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/text_styles.dart';
import 'kapp_icon.dart';

/// A white card with a hairline border — the base of list rows and form groups.
class KappCard extends StatelessWidget {
  const KappCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(KappSpace.s16),
    this.radius = KappRadius.card,
    this.onTap,
    this.color,
    this.shadow = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius radius;
  final VoidCallback? onTap;
  final Color? color;

  /// Floating cards on top of the map or a photo have a soft shadow instead of a border.
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: color ?? c.surface,
          borderRadius: radius,
          border: shadow ? null : Border.all(color: c.border),
          boxShadow: shadow ? [BoxShadow(color: c.shadow, offset: const Offset(0, 6), blurRadius: 20)] : null,
        ),
        child: child,
      ),
    );
  }
}

/// A rounded photo from the assets.
class Photo extends StatelessWidget {
  const Photo(
    this.asset, {
    super.key,
    this.size,
    this.width,
    this.height,
    this.radius = 12,
    this.circle = false,
    this.alignment = Alignment.center,
  });

  final String asset;
  final double? size;
  final double? width;
  final double? height;
  final double radius;
  final bool circle;

  /// Which part of the photo stays visible when it is cropped.
  final Alignment alignment;

  /// For a dog photo in a wide frame: keeps the upper part, where the dog's head usually is.
  static const dogHead = Alignment(0, -0.6);

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      asset,
      width: width ?? size,
      height: height ?? size,
      fit: BoxFit.cover,
      alignment: alignment,
    );
    if (circle) return ClipOval(child: image);
    return ClipRRect(borderRadius: BorderRadius.circular(radius), child: image);
  }
}

/// Figma "List Row": photo or icon, title, subtitle and a chevron.
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.photo,
    this.onTap,
    this.trailing,
    this.titleColor,
    this.iconColor,
  });

  final String title;
  final String? subtitle;
  final String? icon;
  final String? photo;
  final VoidCallback? onTap;

  /// Replaces the chevron, e.g. with a switch or a time.
  final Widget? trailing;
  final Color? titleColor;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: onTap != null,
      child: KappCard(
        onTap: onTap,
        child: Row(
          children: [
            if (photo != null) ...[Photo(photo!, size: 44, radius: 14), const SizedBox(width: 12)],
            if (photo == null && icon != null) ...[
              KappIcon(icon!, size: 24, color: iconColor ?? titleColor ?? c.text),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: KappText.label.copyWith(color: titleColor ?? c.text)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(subtitle!, style: KappText.caption.copyWith(color: c.muted)),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            trailing ??
                (onTap != null ? KappIcon(KappIcons.chevronRight, size: 18, color: c.accent) : const SizedBox()),
          ],
        ),
      ),
    );
  }
}

/// Figma "Info Card": a softly tinted note with a heading and a short text.
class InfoCard extends StatelessWidget {
  const InfoCard({super.key, required this.title, required this.body, this.icon});

  final String title;
  final String body;
  final String? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(KappSpace.s20),
      decoration: BoxDecoration(color: c.soft, borderRadius: KappRadius.card),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[KappIcon(icon!, size: 22, color: c.accent), const SizedBox(width: 12)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: KappText.heading.copyWith(color: c.text)),
                const SizedBox(height: 8),
                Text(body, style: KappText.body.copyWith(color: c.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Figma "Toggle Row": a label with a switch on a white card.
class ToggleRow extends StatelessWidget {
  const ToggleRow({super.key, required this.label, required this.value, required this.onChanged, this.subtitle});

  final String label;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MergeSemantics(
      child: KappCard(
        onTap: () => onChanged(!value),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: KappText.label.copyWith(color: c.text)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(subtitle!, style: KappText.caption.copyWith(color: c.muted)),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Switch.adaptive(value: value, onChanged: onChanged, activeTrackColor: c.brand),
          ],
        ),
      ),
    );
  }
}

/// Several rows in one white card with thin dividers (Figma "List / Group").
class GroupCard extends StatelessWidget {
  const GroupCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: KappRadius.card,
        border: Border.all(color: c.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: c.border),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// One row inside a [GroupCard]: a label (and subtitle) with optional trailing content.
class GroupRow extends StatelessWidget {
  const GroupRow({super.key, required this.label, this.subtitle, this.trailing, this.onTap, this.selected = false});

  final String label;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Shows a check mark (single choice lists like language and appearance).
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: onTap != null,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: KappSpace.s16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: KappText.label.copyWith(color: c.text)),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(subtitle!, style: KappText.caption.copyWith(color: c.muted)),
                    ],
                  ],
                ),
              ),
              if (trailing != null) trailing!,
              if (selected) KappIcon(KappIcons.check, size: 20, color: c.accent),
            ],
          ),
        ),
      ),
    );
  }
}

/// A section title inside a screen (Manrope 17), with an optional action on the right.
class SectionHeading extends StatelessWidget {
  const SectionHeading(this.text, {super.key, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: KappSpace.s8),
      child: Row(
        children: [
          Expanded(
            child: Text(text, style: KappText.heading.copyWith(color: context.colors.text)),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

/// A row with a coloured round badge, e.g. in the Käpad earning list or the help topics.
class IconBadge extends StatelessWidget {
  const IconBadge(this.icon, {super.key, this.size = 40, this.color, this.iconColor});

  final String icon;
  final double size;
  final Color? color;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color ?? c.soft, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: KappIcon(icon, size: size * 0.5, color: iconColor ?? c.accent),
    );
  }
}
