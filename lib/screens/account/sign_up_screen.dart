import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/text_styles.dart';
import '../../widgets/buttons.dart';
import '../../widgets/inputs.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/park_card.dart';
import '../../widgets/screen.dart';

/// Figma "Account / Sign Up". After creating the account the router shows Legal / Consent.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _createAccount() {
    final error = validateCredentials(_email.text, _password.text);
    if (error != null) return showDone(context, error);
    context.read<AppState>().signUp(name: _name.text.trim(), email: _email.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = context.watch<AppState>();
    return KappScreen(
      title: context.t('signUp.title'),
      subtitle: context.t('signUp.subtitle'),
      children: [
        Container(
          padding: const EdgeInsets.all(KappSpace.s12),
          decoration: BoxDecoration(color: c.soft, borderRadius: KappRadius.card),
          child: Row(
            children: [
              FaceStack(photos: app.visitorsOf(app.nearestPark.id).map((d) => d.photo).take(4).toList(), size: 32),
              const SizedBox(width: 10),
              Expanded(
                child: Text(context.t('signUp.joinOthers'), style: KappText.label.copyWith(color: c.text)),
              ),
            ],
          ),
        ),
        KappButton(
          label: context.t('auth.continueWithApple'),
          icon: KappIcons.apple,
          style: ButtonStyleKind.apple,
          // Sign in with Apple needs a paid Apple developer account; disabled until then.
          onPressed: null,
        ),
        OrDivider(context.t('auth.orWithEmail')),
        KappTextField(label: context.t('signUp.name'), hint: context.t('signUp.nameHint'), controller: _name),
        KappTextField(
          label: context.t('auth.email'),
          hint: context.t('signUp.emailHint'),
          controller: _email,
          keyboardType: TextInputType.emailAddress,
        ),
        KappTextField(
          label: context.t('auth.password'),
          hint: context.t('auth.passwordHint'),
          controller: _password,
          obscure: true,
        ),
        Text(context.t('signUp.terms'), style: KappText.caption.copyWith(color: c.muted)),
      ],
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          KappButton(label: context.t('auth.createAccount'), trailingArrow: true, onPressed: _createAccount),
          KappLink(
            label: context.t('signUp.haveAccount'),
            center: true,
            onPressed: () => context.pushReplacement(Routes.logIn),
          ),
        ],
      ),
    );
  }
}

/// Returns a translation key of the problem, or null when the e-mail and password look fine.
String? validateCredentials(String email, String password) {
  if (!email.contains('@') || !email.contains('.')) return 'auth.invalidEmail';
  if (password.length < 8) return 'auth.shortPassword';
  return null;
}
