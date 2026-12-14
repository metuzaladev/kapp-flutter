import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';

import '../../l10n/translations.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/inputs.dart';
import '../../widgets/screen.dart';

/// Figma "Contribution / Add Park": suggest a new dog park for the map.
class AddParkScreen extends StatefulWidget {
  const AddParkScreen({super.key});

  @override
  State<AddParkScreen> createState() => _AddParkScreenState();
}

class _AddParkScreenState extends State<AddParkScreen> {
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _description = TextEditingController();
  bool _fenced = true;
  bool _photoAdded = false;

  @override
  void dispose() {
    for (final c in [_name, _address, _description]) {
      c.dispose();
    }
    super.dispose();
  }

  void _send() {
    if (_name.text.trim().isEmpty || _address.text.trim().isEmpty) return showDone(context, 'addPark.missing');
    context.read<AppState>().sendReport(kind: 'park', about: _name.text.trim(), text: _address.text);
    showDone(context, 'addPark.sent');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return KappScreen(
      title: context.t('addPark.title'),
      subtitle: context.t('addPark.subtitle'),
      children: [
        KappTextField(label: context.t('addPark.name'), hint: context.t('addPark.nameHint'), controller: _name),
        KappTextField(
          label: context.t('addPark.location'),
          hint: context.t('addPark.locationHint'),
          controller: _address,
        ),
        KappTextField(
          label: context.t('addPark.description'),
          hint: context.t('addPark.descriptionHint'),
          controller: _description,
          maxLines: 4,
        ),
        AddBox(
          title: context.t(_photoAdded ? 'common.photoAdded' : 'addPark.photo'),
          subtitle: context.t('addPark.photoHint'),
          onTap: () => setState(() => _photoAdded = true),
        ),
        ToggleRow(label: context.t('addPark.fenced'), value: _fenced, onChanged: (v) => setState(() => _fenced = v)),
        InfoCard(title: context.t('addPark.reviewTitle'), body: context.t('addPark.reviewBody')),
      ],
      bottom: KappButton(label: context.t('addPark.send'), onPressed: _send),
    );
  }
}
