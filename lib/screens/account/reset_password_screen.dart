import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/translations.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/text_styles.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/inputs.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';

/// Figma "Account / Reset Password": e-mail field and the three steps.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _send() {
    if (!_email.text.contains('@')) return showDone(context, 'auth.invalidEmail');
    showDone(context, 'resetPassword.sent');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return KappScreen(
      title: context.t('resetPassword.title'),
      subtitle: context.t('resetPassword.subtitle'),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: c.soft, borderRadius: KappRadius.card),
            alignment: Alignment.center,
            child: KappIcon(KappIcons.lock, size: 26, color: c.accent),
          ),
        ),
        KappTextField(
          label: context.t('auth.email'),
          hint: context.t('auth.emailHint'),
          controller: _email,
          keyboardType: TextInputType.emailAddress,
        ),
        KappButton(label: context.t('resetPassword.send'), trailingArrow: true, onPressed: _send),
        KappCard(
          child: Column(children: spaced([for (var step = 1; step <= 3; step++) _Step(number: step)], KappSpace.s16)),
        ),
        KappLink(label: context.t('resetPassword.backToLogIn'), center: true, onPressed: () => context.pop()),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final first = number == 1;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(color: first ? c.brand : c.soft, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Text('$number', style: KappText.caption.copyWith(color: first ? c.onBrand : c.muted)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.t('resetPassword.step${number}Title'), style: KappText.label.copyWith(color: c.text)),
              Text(context.t('resetPassword.step${number}Body'), style: KappText.caption.copyWith(color: c.muted)),
            ],
          ),
        ),
      ],
    );
  }
}
