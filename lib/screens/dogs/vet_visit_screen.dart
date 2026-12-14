import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../l10n/translations.dart';
import '../../widgets/buttons.dart';
import '../../widgets/inputs.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';

/// Figma "Health / Vet Visit".
class VetVisitScreen extends StatefulWidget {
  const VetVisitScreen({super.key, required this.dogId});

  final String dogId;

  @override
  State<VetVisitScreen> createState() => _VetVisitScreenState();
}

class _VetVisitScreenState extends State<VetVisitScreen> {
  final _title = TextEditingController();
  final _clinic = TextEditingController();
  final _notes = TextEditingController();
  DateTime _date = DateTime.now();
  bool _fileAdded = false;

  @override
  void dispose() {
    for (final c in [_title, _clinic, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (_title.text.trim().isEmpty) return showDone(context, 'vetVisit.titleNeeded');
    context.read<AppState>().addVetVisit(
      VetVisit(title: _title.text.trim(), date: _date, clinic: _clinic.text.trim(), notes: _notes.text.trim()),
    );
    showDone(context, 'common.saved');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final dog = context.watch<AppState>().dog(widget.dogId);
    return KappScreen(
      title: context.t('vetVisit.title'),
      subtitle: context.t('health.privateFor', {'dog': dog.name}),
      children: [
        KappTextField(label: context.t('vetVisit.name'), hint: context.t('vetVisit.nameHint'), controller: _title),
        DateField(label: context.t('common.date'), value: _date, onChanged: (d) => setState(() => _date = d)),
        KappTextField(label: context.t('vetVisit.clinic'), hint: context.t('vetVisit.clinicHint'), controller: _clinic),
        KappTextField(
          label: context.t('vetVisit.notes'),
          hint: context.t('vetVisit.notesHint'),
          controller: _notes,
          maxLines: 4,
        ),
        AddBox(
          icon: KappIcons.image,
          title: context.t(_fileAdded ? 'vetVisit.fileAdded' : 'vetVisit.files'),
          subtitle: context.t('vetVisit.filesHint'),
          onTap: () => setState(() => _fileAdded = true),
        ),
      ],
      bottom: KappButton(label: context.t('vetVisit.save'), onPressed: _save),
    );
  }
}
