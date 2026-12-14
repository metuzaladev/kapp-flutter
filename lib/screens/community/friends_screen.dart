import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../l10n/describe.dart';
import '../../l10n/format.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../widgets/badges.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/inputs.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';

/// Figma "Community / Friends": the user's friends with what they are up to.
///
/// Above the friends are the friend requests waiting for an answer, below them dog owners
/// from the parks the user can send a request to.
class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  String _query = '';

  /// Search by the person's or the dog's name.
  bool _matches(AppState app, Person person) {
    final query = _query.toLowerCase();
    return person.name.toLowerCase().contains(query) || app.dog(person.dogId).name.toLowerCase().contains(query);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final requests = app.friendRequests.where((p) => _matches(app, p)).toList();
    final friends = app.friends.where((p) => _matches(app, p));
    final others = app.otherPeople.where((p) => _matches(app, p)).toList();
    return KappScreen(
      title: context.t('friends.title'),
      subtitle: context.t('friends.subtitle'),
      headerTrailing: KappRoundButton(
        icon: KappIcons.messageCircle,
        tooltip: context.t('inbox.title'),
        size: 48,
        onPressed: () => context.push(Routes.inbox),
      ),
      children: [
        SearchField(
          label: context.t('friends.search'),
          hint: context.t('friends.searchHint'),
          onChanged: (value) => setState(() => _query = value),
        ),
        if (requests.isNotEmpty) ...[
          SectionHeading(context.t('friends.requests')),
          for (final person in requests)
            ListRow(
              photo: person.avatar,
              title: personAndDog(context, person),
              subtitle: context.t('friends.wantsToBeFriends'),
              onTap: () => context.push(Routes.friend(person.id)),
              trailing: KappButton(
                label: context.t('friends.accept'),
                small: true,
                expand: false,
                onPressed: () => app.acceptFriendRequest(person.id),
              ),
            ),
          SectionHeading(context.t('friends.yourFriends')),
        ],
        for (final person in friends)
          ListRow(
            photo: person.avatar,
            title: personAndDog(context, person),
            subtitle: friendActivity(context, person),
            onTap: () => context.push(Routes.friend(person.id)),
          ),
        KappButton(label: context.t('friends.planTogether'), onPressed: () => context.push(Routes.meetups)),
        if (others.isNotEmpty) ...[
          SectionHeading(context.t('friends.findNew')),
          for (final person in others) _PersonRow(person: person),
        ],
        InfoCard(title: context.t('friends.newTitle'), body: context.t('friends.newBody')),
      ],
    );
  }
}

/// A dog owner who is not a friend yet, with "Lisa" or, after that, "Kutse saadetud".
class _PersonRow extends StatelessWidget {
  const _PersonRow({required this.person});

  final Person person;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final sent = app.friendshipWith(person.id) == Friendship.requestSent;
    return ListRow(
      photo: person.avatar,
      title: personAndDog(context, person),
      subtitle: dogSummary(context, app.dog(person.dogId)),
      onTap: () => context.push(Routes.friend(person.id)),
      trailing: sent
          ? KappTag(label: context.t('friends.sent'), icon: KappIcons.userCheck)
          : KappButton(
              label: context.t('friends.add'),
              icon: KappIcons.userPlus,
              small: true,
              expand: false,
              style: ButtonStyleKind.secondary,
              onPressed: () => app.sendFriendRequest(person.id),
            ),
    );
  }
}

/// "Täna Politseiaia pargis kell 17.00", "Viimati Karjamaa pargis · eile" …
String friendActivity(BuildContext context, Person person) {
  final app = context.watch<AppState>();
  final park = person.activityParkId == null ? null : app.park(person.activityParkId!);
  final now = DateTime.now();
  return switch (person.activity) {
    FriendActivity.plannedToday => context.t('friends.activity.plannedToday', {
      'park': park!.shortName,
      'time': context.format.time(DateTime(now.year, now.month, now.day, 17)),
    }),
    FriendActivity.seenYesterday => context.t('friends.activity.seenYesterday', {'park': park!.shortName}),
    FriendActivity.lookingForCalmFriends => context.t('friends.activity.lookingForCalmFriends'),
    null => context.t('friends.activity.none'),
  };
}
