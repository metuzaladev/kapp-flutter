import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../l10n/translations.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/chips.dart';
import '../../widgets/inputs.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';

/// The kinds of problems in a park.
enum IssueKind { glass, equipment, other }

/// Figma "Park / Report Issue": tell others about broken glass, equipment and so on.
class ReportIssueScreen extends StatefulWidget {
  const ReportIssueScreen({super.key, required this.parkId});

  final String parkId;

  @override
  State<ReportIssueScreen> createState() => _ReportIssueScreenState();
}

class _ReportIssueScreenState extends State<ReportIssueScreen> {
  IssueKind _kind = IssueKind.glass;
  final _text = TextEditingController();
  bool _showOnPark = true;
  bool _photoAdded = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send() {
    if (_text.text.trim().isEmpty) return showDone(context, 'report.describeFirst');
    context.read<AppState>().sendReport(kind: 'parkIssue', about: widget.parkId, text: _text.text);
    showDone(context, 'report.sent');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final park = context.watch<AppState>().park(widget.parkId);
    return KappScreen(
      title: context.t('report.title'),
      subtitle: park.name,
      children: [
        ChoiceChips<IssueKind>(
          values: IssueKind.values,
          selected: _kind,
          label: (k) => context.t('report.kind.${k.name}'),
          icon: (k) => switch (k) {
            IssueKind.glass => KappIcons.triangleAlert,
            IssueKind.equipment => KappIcons.fence,
            IssueKind.other => KappIcons.info,
          },
          onSelected: (k) => setState(() => _kind = k),
        ),
        KappTextField(
          label: context.t('report.whatHappened'),
          hint: context.t('report.hint'),
          controller: _text,
          maxLines: 4,
        ),
        AddBox(
          title: context.t(_photoAdded ? 'common.photoAdded' : 'common.addPhoto'),
          subtitle: context.t('report.photoHint'),
          onTap: () => setState(() => _photoAdded = true),
        ),
        ToggleRow(
          label: context.t('report.showOnPark'),
          value: _showOnPark,
          onChanged: (v) => setState(() => _showOnPark = v),
        ),
        InfoCard(title: context.t('report.calmTitle'), body: context.t('report.calmBody')),
      ],
      bottom: KappButton(label: context.t('report.send'), onPressed: _send),
    );
  }
}
