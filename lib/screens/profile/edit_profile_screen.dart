import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../l10n/translations.dart';
import '../../theme/text_styles.dart';
import '../../widgets/buttons.dart';
import '../../widgets/chips.dart';
import '../../widgets/inputs.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';

/// Interests the user can pick, with their icons.
const _interests = {
  'walking': KappIcons.footprints,
  'nature': KappIcons.trees,
  'dogs': KappIcons.dog,
  'training': KappIcons.trophy,
};

/// Figma "Profile / Edit".
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _region = TextEditingController();
  final _bio = TextEditingController();
  Set<String> _chosen = {};
  bool _filled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_filled) return;
    final profile = context.read<AppState>().profile;
    _name.text = profile.name;
    _email.text = profile.email;
    _region.text = profile.region;
    _bio.text = profile.bio;
    _chosen = {...profile.interests};
    _filled = true;
  }

  @override
  void dispose() {
    for (final c in [_name, _email, _region, _bio]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (_name.text.trim().isEmpty) return showDone(context, 'editProfile.nameNeeded');
    final app = context.read<AppState>();
    app.updateProfile(
      app.profile.copyWith(
        name: _name.text.trim(),
        email: _email.text.trim(),
        region: _region.text.trim(),
        bio: _bio.text.trim(),
        interests: _chosen,
      ),
    );
    showDone(context, 'common.saved');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return KappScreen(
      title: context.t('editProfile.title'),
      subtitle: context.t('editProfile.subtitle'),
      children: [
        KappTextField(label: context.t('editProfile.name'), controller: _name),
        KappTextField(
          label: context.t('auth.email'),
          hint: context.t('auth.emailHint'),
          controller: _email,
          keyboardType: TextInputType.emailAddress,
        ),
        KappTextField(label: context.t('editProfile.region'), controller: _region),
        KappTextField(label: context.t('editProfile.bio'), controller: _bio, maxLines: 3),
        Text(context.t('editProfile.interests'), style: KappText.heading),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final entry in _interests.entries)
              KappChip(
                label: context.t('editProfile.interest.${entry.key}'),
                icon: entry.value,
                selected: _chosen.contains(entry.key),
                onTap: () =>
                    setState(() => _chosen.contains(entry.key) ? _chosen.remove(entry.key) : _chosen.add(entry.key)),
              ),
          ],
        ),
      ],
      bottom: KappButton(label: context.t('editProfile.save'), onPressed: _save),
    );
  }
}
