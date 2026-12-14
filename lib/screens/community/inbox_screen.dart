import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../l10n/describe.dart';
import '../../l10n/format.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../widgets/cards.dart';
import '../../widgets/inputs.dart';
import '../../widgets/screen.dart';

/// Figma "Messages / Inbox": conversations with park friends.
class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final conversations = app.conversations.where(
      (c) => app.person(c.personId).name.toLowerCase().contains(_query.toLowerCase()),
    );
    return KappScreen(
      title: context.t('inbox.title'),
      subtitle: context.t('inbox.subtitle'),
      children: [
        SearchField(
          label: context.t('inbox.search'),
          hint: context.t('inbox.searchHint'),
          onChanged: (value) => setState(() => _query = value),
        ),
        for (final conversation in conversations)
          ListRow(
            photo: app.person(conversation.personId).avatar,
            title: personAndDog(context, app.person(conversation.personId)),
            subtitle: '${conversation.last.text} · ${messageTime(context, conversation.last.time)}',
            onTap: () => context.push(Routes.conversation(conversation.personId)),
          ),
      ],
    );
  }
}

/// "12.42" today, "eile" yesterday, the weekday ("E") within a week, otherwise the date.
String messageTime(BuildContext context, DateTime time) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(time.year, time.month, time.day);
  final daysAgo = today.difference(day).inDays;
  if (daysAgo == 0) return context.format.time(time);
  if (daysAgo == 1) return context.t('feed.yesterday');
  if (daysAgo < 7) return context.format.weekdayLetter(time);
  return DateFormat('dd.MM').format(time);
}
