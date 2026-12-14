import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../l10n/translations.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/text_styles.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/inputs.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';

/// Figma "Account / Delete": what will be deleted, download of the data and the password check.
class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final _password = TextEditingController();

  /// The keys of the five things that are deleted (`deleteAccount.item1` … `item5`).
  static const _items = [1, 2, 3, 4, 5];

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _delete() {
    if (_password.text.length < 8) return showDone(context, 'deleteAccount.passwordNeeded');
    context.read<AppState>().deleteAccount();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return KappScreen(
      title: context.t('deleteAccount.title'),
      subtitle: context.t('deleteAccount.subtitle'),
      children: [
        SectionHeading(context.t('deleteAccount.whatIsDeleted')),
        KappCard(
          child: Column(
            children: spaced([
              for (final i in _items)
                Row(
                  children: [
                    KappIcon(KappIcons.trash, size: 18, color: c.danger),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(context.t('deleteAccount.item$i'), style: KappText.bodySmall.copyWith(color: c.text)),
                    ),
                  ],
                ),
            ], KappSpace.s12),
          ),
        ),
        Text(context.t('deleteAccount.messagesStay'), style: KappText.caption.copyWith(color: c.muted)),
        KappButton(
          label: context.t('deleteAccount.download'),
          style: ButtonStyleKind.secondary,
          // Data export is not built yet, so the button is shown disabled (honest buttons rule).
          onPressed: null,
        ),
        KappTextField(
          label: context.t('auth.password'),
          hint: context.t('deleteAccount.passwordHint'),
          controller: _password,
          obscure: true,
        ),
      ],
      bottom: KappButton(label: context.t('deleteAccount.confirm'), style: ButtonStyleKind.danger, onPressed: _delete),
    );
  }
}
