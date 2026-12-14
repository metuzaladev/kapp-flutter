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
import '../../widgets/cards.dart';
import '../../widgets/inputs.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';
import 'sign_up_screen.dart';

/// Figma "Account / Log In".
class LogInScreen extends StatefulWidget {
  const LogInScreen({super.key});

  @override
  State<LogInScreen> createState() => _LogInScreenState();
}

class _LogInScreenState extends State<LogInScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _logIn() {
    final error = validateCredentials(_email.text, _password.text);
    if (error != null) return showDone(context, error);
    context.read<AppState>().signIn();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = context.watch<AppState>();
    final park = app.nearestPark;
    return KappScreen(
      title: context.t('logIn.title'),
      subtitle: context.t('logIn.subtitle'),
      children: [
        KappCard(
          shadow: true,
          padding: const EdgeInsets.all(KappSpace.s12),
          child: Row(
            children: [
              Photo(app.myDog.photo, size: 52, radius: 14),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.t('logIn.dogWaiting', {'dog': app.myDog.name}),
                      style: KappText.label.copyWith(color: c.text),
                    ),
                    Text(
                      context.t('logIn.dogsInPark', {
                        'park': park.shortName,
                        'dogs': context.plural('common.dogs', app.visitorsOf(park.id).length),
                      }),
                      style: KappText.caption.copyWith(color: c.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        KappButton(
          label: context.t('logIn.withApple'),
          icon: KappIcons.apple,
          style: ButtonStyleKind.apple,
          // Sign in with Apple needs a paid Apple developer account; disabled until then.
          onPressed: null,
        ),
        OrDivider(context.t('auth.orWithEmail')),
        KappTextField(
          label: context.t('auth.email'),
          hint: context.t('auth.emailHint'),
          controller: _email,
          keyboardType: TextInputType.emailAddress,
        ),
        KappTextField(label: context.t('auth.password'), hint: '••••••••', controller: _password, obscure: true),
        KappButton(label: context.t('logIn.submit'), trailingArrow: true, onPressed: _logIn),
        KappLink(
          label: context.t('logIn.forgotPassword'),
          center: true,
          onPressed: () => context.push(Routes.resetPassword),
        ),
        KappButton(
          label: context.t('logIn.newAccount'),
          style: ButtonStyleKind.secondary,
          onPressed: () => context.pushReplacement(Routes.signUp),
        ),
      ],
    );
  }
}
