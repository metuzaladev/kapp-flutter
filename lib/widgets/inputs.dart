import 'package:flutter/material.dart';

import '../l10n/format.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/text_styles.dart';
import 'kapp_icon.dart';

/// Figma "Input": a white rounded box with a small label above the value.
class KappTextField extends StatelessWidget {
  const KappTextField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.obscure = false,
    this.keyboardType,
    this.maxLines = 1,
    this.onChanged,
    this.trailing,
    this.readOnly = false,
    this.onTap,
  });

  final String label;
  final String? hint;
  final TextEditingController? controller;
  final bool obscure;
  final TextInputType? keyboardType;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final Widget? trailing;

  /// Read-only fields open a picker on tap (dates, region).
  final bool readOnly;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // The TextField fills the whole box, so the whole box is the tap target (not only the
    // 22 px line of text). Its top padding leaves room for the label, which is drawn on top
    // and ignores taps.
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: KappRadius.card,
          border: Border.all(color: c.border, width: 1.5),
        ),
        child: Row(
          children: [
            Expanded(
              child: Stack(
                children: [
                  TextField(
                    controller: controller,
                    obscureText: obscure,
                    keyboardType: keyboardType,
                    maxLines: maxLines,
                    minLines: 1,
                    readOnly: readOnly,
                    onTap: onTap,
                    onChanged: onChanged,
                    // Autofill hints let the phone (and the qa-lab test agent) know which field
                    // takes the e-mail address and which the password, in any language.
                    autofillHints: switch ((keyboardType, obscure)) {
                      (_, true) => const [AutofillHints.password],
                      (TextInputType.emailAddress, _) => const [AutofillHints.email],
                      _ => null,
                    },
                    style: KappText.body.copyWith(color: c.text),
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      // 12 px edge + 18 px label + 4 px gap above the text.
                      contentPadding: EdgeInsets.fromLTRB(16, 34, trailing == null ? 16 : 0, 12),
                      hintText: hint,
                      hintStyle: KappText.body.copyWith(color: c.muted),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    top: 12,
                    child: IgnorePointer(
                      child: Text(label, style: KappText.caption.copyWith(color: c.muted)),
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) Padding(padding: const EdgeInsets.fromLTRB(12, 0, 16, 0), child: trailing!),
          ],
        ),
      ),
    );
  }
}

/// A read-only field that opens the date picker, e.g. "Kuupäev · 12.07.2026".
class DateField extends StatelessWidget {
  const DateField({super.key, required this.label, required this.value, required this.onChanged, this.hint});

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return ValueField(
      label: label,
      value: value == null ? null : context.format.date(value!),
      hint: hint,
      icon: KappIcons.calendar,
      onTap: () async {
        final now = DateTime.now();
        final picked = await showDatePicker(
          context: context,
          initialDate: value ?? now,
          firstDate: DateTime(now.year - 20),
          lastDate: DateTime(now.year + 5),
        );
        if (picked != null) onChanged(picked);
      },
    );
  }
}

/// Looks like [KappTextField] but only shows a value and reacts to a tap
/// (date, time, park or dog choice).
class ValueField extends StatelessWidget {
  const ValueField({super.key, required this.label, required this.value, this.hint, this.icon, this.onTap});

  final String label;
  final String? value;
  final String? hint;
  final String? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: onTap != null,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: KappRadius.card,
            border: Border.all(color: c.border, width: 1.5),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: KappText.caption.copyWith(color: c.muted)),
                    const SizedBox(height: 4),
                    Text(value ?? hint ?? '', style: KappText.body.copyWith(color: value == null ? c.muted : c.text)),
                  ],
                ),
              ),
              if (icon != null) ...[const SizedBox(width: 12), KappIcon(icon!, size: 20, color: c.accent)],
            ],
          ),
        ),
      ),
    );
  }
}

/// A search box with a magnifier (friends, conversations and help topics).
class SearchField extends StatelessWidget {
  const SearchField({super.key, required this.label, required this.hint, this.onChanged});

  final String label;
  final String hint;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return KappTextField(
      label: label,
      hint: hint,
      onChanged: onChanged,
      trailing: KappIcon(KappIcons.search, size: 22, color: context.colors.accent),
    );
  }
}

/// A thin line with a word in the middle, e.g. "— või e-postiga —".
class OrDivider extends StatelessWidget {
  const OrDivider(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        Expanded(child: Divider(color: c.border)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: KappSpace.s12),
          child: Text(text, style: KappText.caption.copyWith(color: c.muted)),
        ),
        Expanded(child: Divider(color: c.border)),
      ],
    );
  }
}

/// A dashed "add" box, e.g. "Lisa foto · Vali foto oma telefonist".
class AddBox extends StatelessWidget {
  const AddBox({super.key, required this.title, required this.subtitle, required this.onTap, this.icon});

  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: CustomPaint(
          painter: _DashedBorderPainter(color: c.accent),
          child: Container(
            padding: const EdgeInsets.all(KappSpace.s16),
            decoration: BoxDecoration(color: c.soft, borderRadius: KappRadius.card),
            child: Row(
              children: [
                KappIcon(icon ?? KappIcons.camera, size: 24, color: c.accent),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: KappText.label.copyWith(color: c.accent)),
                      const SizedBox(height: 2),
                      Text(subtitle, style: KappText.caption.copyWith(color: c.muted)),
                    ],
                  ),
                ),
                KappIcon(KappIcons.plus, size: 22, color: c.accent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final rect = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(16));
    final path = Path()..addRRect(rect);
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 11) {
        canvas.drawPath(metric.extractPath(d, d + 6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) => old.color != color;
}
