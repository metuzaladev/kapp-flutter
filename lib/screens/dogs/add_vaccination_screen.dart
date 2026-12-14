import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../l10n/translations.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/inputs.dart';
import '../../widgets/screen.dart';

/// Figma "Health / Add Vaccination".
class AddVaccinationScreen extends StatefulWidget {
  const AddVaccinationScreen({super.key, required this.dogId});

  final String dogId;

  @override
  State<AddVaccinationScreen> createState() => _AddVaccinationScreenState();
}

class _AddVaccinationScreenState extends State<AddVaccinationScreen> {
  final _name = TextEditingController();
  DateTime _date = DateTime.now();
  DateTime? _nextDue;
  bool _document = false;
  bool _remind = true;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (_name.text.trim().isEmpty) return showDone(context, 'vaccination.nameNeeded');
    context.read<AppState>().addVaccination(
      Vaccination(name: _name.text.trim(), date: _date, nextDue: _nextDue, hasDocument: _document, remind: _remind),
    );
    showDone(context, 'common.saved');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final dog = context.watch<AppState>().dog(widget.dogId);
    return KappScreen(
      title: context.t('vaccination.title'),
      subtitle: context.t('health.privateFor', {'dog': dog.name}),
      children: [
        KappTextField(label: context.t('vaccination.name'), hint: context.t('vaccination.nameHint'), controller: _name),
        DateField(label: context.t('common.date'), value: _date, onChanged: (d) => setState(() => _date = d)),
        DateField(
          label: context.t('vaccination.nextDue'),
          hint: context.t('vaccination.nextDueHint'),
          value: _nextDue,
          onChanged: (d) => setState(() => _nextDue = d),
        ),
        AddBox(
          title: context.t(_document ? 'common.photoAdded' : 'vaccination.document'),
          subtitle: context.t('vaccination.documentHint'),
          onTap: () => setState(() => _document = true),
        ),
        ToggleRow(
          label: context.t('vaccination.remind'),
          value: _remind,
          onChanged: (v) => setState(() => _remind = v),
        ),
      ],
      bottom: KappButton(label: context.t('common.save'), onPressed: _save),
    );
  }
}
