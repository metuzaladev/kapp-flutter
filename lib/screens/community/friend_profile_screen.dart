import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../l10n/describe.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../theme/colors.dart';
import '../../theme/text_styles.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';
import '../dogs/dog_profile_screen.dart';

/// Figma "Community / Friend Profile": a friend — or another dog owner — and their dog.
///
/// The buttons depend on the friendship: friends can write and invite each other to the
/// park, everyone else first gets a friend request button.
class FriendProfileScreen extends StatelessWidget {
  const FriendProfileScreen({super.key, required this.personId});

  final String personId;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = context.watch<AppState>();
    final person = app.person(personId);
    final dog = app.dog(person.dogId);
    final friendship = app.friendshipWith(person.id);
    final since = person.friendSince == null ? null : DateFormat('MM.yyyy').format(person.friendSince!);
    return KappScreen(
      title: personAndDog(context, person),
      subtitle: since == null ? 'Tallinn' : context.t('friendProfile.since', {'date': since}),
      children: [
        Photo(dog.photo, height: 190, width: double.infinity, radius: 16, alignment: Photo.dogHead),
        if (person.traits.isNotEmpty) TraitChips(traits: person.traits),
        if (person.bio.isNotEmpty) Text(person.bio, style: KappText.body.copyWith(color: c.muted)),
        ..._actions(context, person, friendship),
        ListRow(
          photo: dog.photo,
          title: context.t('friendProfile.dogProfile', {'dog': dog.name}),
          subtitle: '${breedName(context, dog)} · ${dogAge(context, dog, short: false)}',
        ),
        ListRow(
          icon: KappIcons.shield,
          title: context.t('friendProfile.reportOrBlock'),
          subtitle: context.t('friendProfile.reportOrBlockBody'),
          onTap: () => context.push(Routes.reportUser(person.id)),
        ),
      ],
    );
  }

  List<Widget> _actions(BuildContext context, Person person, Friendship friendship) {
    final app = context.read<AppState>();
    return switch (friendship) {
      Friendship.friends => [
        KappButton(
          label: context.t('friendProfile.message'),
          onPressed: () => context.push(Routes.conversation(person.id)),
        ),
        KappButton(
          label: context.t('friendProfile.invite'),
          style: ButtonStyleKind.secondary,
          onPressed: () => context.push(Routes.planVisit(app.nearestPark.id)),
        ),
      ],
      Friendship.none => [
        KappButton(
          label: context.t('friendProfile.addFriend'),
          icon: KappIcons.userPlus,
          onPressed: () => app.sendFriendRequest(person.id),
        ),
      ],
      Friendship.requestSent => [
        InfoCard(
          icon: KappIcons.userCheck,
          title: context.t('friendProfile.requestSent'),
          body: context.t('friendProfile.requestSentBody', {'name': person.name}),
        ),
        KappButton(
          label: context.t('friendProfile.cancelRequest'),
          style: ButtonStyleKind.secondary,
          onPressed: () => app.cancelFriendRequest(person.id),
        ),
      ],
      Friendship.requestReceived => [
        InfoCard(
          icon: KappIcons.userPlus,
          title: context.t('friendProfile.requestReceived', {'name': person.name}),
          body: context.t('friendProfile.requestReceivedBody'),
        ),
        KappButton(
          label: context.t('friendProfile.accept'),
          icon: KappIcons.check,
          onPressed: () => app.acceptFriendRequest(person.id),
        ),
        KappButton(
          label: context.t('friendProfile.decline'),
          style: ButtonStyleKind.secondary,
          onPressed: () => app.declineFriendRequest(person.id),
        ),
      ],
    };
  }
}
