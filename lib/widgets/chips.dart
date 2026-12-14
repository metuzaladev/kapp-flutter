import 'package:flutter/material.dart';

import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/text_styles.dart';
import 'kapp_icon.dart';

/// Figma "Chip" and "Chip / Icon": a rounded filter or choice.
///
/// Selected chips use the brand colour. Unselected chips are white with a border when they
/// have an icon ("Chip / Icon"), and softly tinted without one ("Chip").
class KappChip extends StatelessWidget {
  const KappChip({super.key, required this.label, required this.selected, this.onTap, this.icon});

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final String? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final withIcon = icon != null;
    final Color background;
    final Color foreground;
    if (selected) {
      background = c.brand;
      foreground = c.onBrand;
    } else if (withIcon) {
      background = c.surface;
      foreground = c.text;
    } else {
      background = c.soft;
      foreground = c.accent;
    }
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 48, // Android's minimum tap target height
          padding: EdgeInsets.only(left: withIcon ? 12 : 16, right: 16),
          decoration: BoxDecoration(
            color: background,
            borderRadius: KappRadius.round,
            border: !selected && withIcon ? Border.all(color: c.border) : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (withIcon) ...[KappIcon(icon!, size: 18, color: foreground), const SizedBox(width: 6)],
              Text(label, style: KappText.label.copyWith(color: foreground)),
            ],
          ),
        ),
      ),
    );
  }
}

/// A horizontally scrolling row of chips that reaches the screen edges (Figma "Chip Row").
class ChipRow extends StatelessWidget {
  const ChipRow({super.key, required this.children, this.padding = KappSpace.screen});

  final List<Widget> children;

  /// Left and right padding so the first chip lines up with the screen content.
  final double padding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: padding),
      child: Row(
        children: [
          for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(width: 8), children[i]],
        ],
      ),
    );
  }
}

/// Figma "Segmented Control": two or three equal pills, the selected one in the brand colour.
class SegmentedPills extends StatelessWidget {
  const SegmentedPills({super.key, required this.labels, required this.selected, required this.onSelected});

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              button: true,
              selected: i == selected,
              child: GestureDetector(
                onTap: () => onSelected(i),
                child: Container(
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: i == selected ? c.brand : c.soft, borderRadius: KappRadius.round),
                  child: Text(labels[i], style: KappText.label.copyWith(color: i == selected ? c.onBrand : c.accent)),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Lets the user pick one value from a few chips, e.g. distance "1 km · 5 km · 10 km".
class ChoiceChips<T> extends StatelessWidget {
  const ChoiceChips({
    super.key,
    required this.values,
    required this.selected,
    required this.label,
    required this.onSelected,
    this.icon,
    this.scrolls = false,
  });

  final List<T> values;
  final T? selected;
  final String Function(T value) label;
  final ValueChanged<T> onSelected;
  final String? Function(T value)? icon;

  /// Scroll horizontally to the screen edge instead of wrapping.
  final bool scrolls;

  @override
  Widget build(BuildContext context) {
    final chips = [
      for (final value in values)
        KappChip(
          label: label(value),
          selected: value == selected,
          icon: icon?.call(value),
          onTap: () => onSelected(value),
        ),
    ];
    if (scrolls) return ChipRow(children: chips);
    return Wrap(spacing: 8, runSpacing: 8, children: chips);
  }
}
