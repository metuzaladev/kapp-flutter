import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../l10n/describe.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/chips.dart';
import '../../widgets/inputs.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';

/// Why a user is reported.
enum ReportReason { spam, harassment, other }

/// Figma "Safety / Report or Block".
class ReportUserScreen extends StatefulWidget {
  const ReportUserScreen({super.key, required this.personId});

  final String personId;

  @override
  State<ReportUserScreen> createState() => _ReportUserScreenState();
}

class _ReportUserScreenState extends State<ReportUserScreen> {
  ReportReason _reason = ReportReason.spam;
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _report() {
    if (_text.text.trim().isEmpty) return showDone(context, 'report.describeFirst');
    context.read<AppState>().sendReport(kind: 'person', about: widget.personId, text: _text.text);
    showDone(context, 'safety.reported');
    context.pop();
  }

  void _block() {
    context.read<AppState>().block(widget.personId);
    showDone(context, 'safety.blocked');
    context.go(Routes.friends);
  }

  @override
  Widget build(BuildContext context) {
    final person = context.watch<AppState>().person(widget.personId);
    return KappScreen(
      title: context.t('safety.title'),
      subtitle: context.t('safety.subtitle'),
      children: [
        ListRow(photo: person.avatar, title: personAndDog(context, person), subtitle: context.t('safety.selectedUser')),
        ChoiceChips<ReportReason>(
          values: ReportReason.values,
          selected: _reason,
          label: (r) => context.t('safety.reason.${r.name}'),
          icon: (r) => switch (r) {
            ReportReason.spam => KappIcons.mail,
            ReportReason.harassment => KappIcons.triangleAlert,
            ReportReason.other => KappIcons.info,
          },
          onSelected: (r) => setState(() => _reason = r),
        ),
        KappTextField(
          label: context.t('report.whatHappened'),
          hint: context.t('safety.hint'),
          controller: _text,
          maxLines: 4,
        ),
        InfoCard(title: context.t('safety.privateTitle'), body: context.t('safety.privateBody')),
      ],
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          KappButton(label: context.t('report.send'), onPressed: _report),
          const SizedBox(height: 12),
          KappButton(label: context.t('safety.block'), style: ButtonStyleKind.secondary, onPressed: _block),
        ],
      ),
    );
  }
}
