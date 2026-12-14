import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../l10n/translations.dart';
import '../../theme/colors.dart';
import '../../theme/text_styles.dart';
import '../../widgets/buttons.dart';
import '../../widgets/chips.dart';
import '../../widgets/inputs.dart';
import '../../widgets/screen.dart';
import 'services_screen.dart';

/// "Lisa teenus": the user adds a groomer, trainer, clinic or anything else that is
/// missing from the services list. Not in Figma; built from the same components as the
/// other forms.
class AddServiceScreen extends StatefulWidget {
  const AddServiceScreen({super.key});

  @override
  State<AddServiceScreen> createState() => _AddServiceScreenState();
}

class _AddServiceScreenState extends State<AddServiceScreen> {
  final _name = TextEditingController();
  final _district = TextEditingController();
  final _notes = TextEditingController();
  ServiceKind _kind = ServiceKind.grooming;

  @override
  void dispose() {
    _name.dispose();
    _district.dispose();
    _notes.dispose();
    super.dispose();
  }

  bool get _canSave => _name.text.trim().isNotEmpty && _district.text.trim().isNotEmpty;

  void _save() {
    context.read<AppState>().addService(
      name: _name.text.trim(),
      kind: _kind,
      district: _district.text.trim(),
      description: _notes.text.trim(),
    );
    showDone(context, 'addService.done');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return KappScreen(
      title: context.t('addService.title'),
      subtitle: context.t('addService.subtitle'),
      children: [
        KappTextField(
          label: context.t('addService.name'),
          hint: context.t('addService.nameHint'),
          controller: _name,
          // Rebuild so that the save button turns on as soon as both fields are filled.
          onChanged: (_) => setState(() {}),
        ),
        Text(context.t('addService.kind'), style: KappText.heading.copyWith(color: context.colors.text)),
        ChoiceChips<ServiceKind>(
          values: ServiceKind.values,
          selected: _kind,
          label: (kind) => context.t('services.kind.${kind.name}'),
          icon: serviceIcon,
          onSelected: (kind) => setState(() => _kind = kind),
        ),
        KappTextField(
          label: context.t('addService.district'),
          hint: context.t('addService.districtHint'),
          controller: _district,
          onChanged: (_) => setState(() {}),
        ),
        KappTextField(
          label: context.t('addService.notes'),
          hint: context.t('addService.notesHint'),
          controller: _notes,
          maxLines: 3,
        ),
        Text(context.t('addService.note'), style: KappText.caption.copyWith(color: context.colors.muted)),
      ],
      bottom: KappButton(label: context.t('addService.save'), onPressed: _canSave ? _save : null),
    );
  }
}
