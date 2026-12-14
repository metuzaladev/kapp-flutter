import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/chips.dart';
import '../../widgets/inputs.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';

/// Figma "Visit / Add Review": how the visit went, with an optional public review.
class AddReviewScreen extends StatefulWidget {
  const AddReviewScreen({super.key, required this.parkId});

  final String parkId;

  @override
  State<AddReviewScreen> createState() => _AddReviewScreenState();
}

class _AddReviewScreenState extends State<AddReviewScreen> {
  VisitRating _rating = VisitRating.veryGood;
  final _text = TextEditingController();
  bool _share = true;
  bool _photoAdded = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    context.read<AppState>().rateVisit(parkId: widget.parkId, rating: _rating, text: _share ? _text.text : '');
    showDone(context, 'review.saved');
    context.go(Routes.park(widget.parkId));
  }

  @override
  Widget build(BuildContext context) {
    final park = context.watch<AppState>().park(widget.parkId);
    return KappScreen(
      title: context.t('review.title'),
      subtitle: park.name,
      children: [
        ChoiceChips<VisitRating>(
          values: VisitRating.values,
          selected: _rating,
          label: (r) => context.t('visits.ratingChip.${r.name}'),
          icon: (r) => switch (r) {
            VisitRating.veryGood => KappIcons.starFilled,
            VisitRating.good => KappIcons.star,
            VisitRating.poor => KappIcons.triangleAlert,
          },
          onSelected: (r) => setState(() => _rating = r),
        ),
        KappTextField(
          label: context.t('review.yourExperience'),
          hint: context.t('review.hint'),
          controller: _text,
          maxLines: 4,
        ),
        AddBox(
          title: context.t(_photoAdded ? 'common.photoAdded' : 'common.addPhoto'),
          subtitle: context.t('review.photoHint'),
          onTap: () => setState(() => _photoAdded = true),
        ),
        ToggleRow(label: context.t('review.share'), value: _share, onChanged: (v) => setState(() => _share = v)),
      ],
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          KappButton(label: context.t('review.save'), onPressed: _save),
          KappLink(
            label: context.t('review.noticedProblem'),
            center: true,
            onPressed: () => context.push(Routes.reportIssue(park.id)),
          ),
        ],
      ),
    );
  }
}
