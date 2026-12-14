import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../l10n/describe.dart';
import '../../l10n/format.dart';
import '../../l10n/translations.dart';
import '../../router.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/text_styles.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/inputs.dart';
import '../../widgets/kapp_icon.dart';
import '../../widgets/screen.dart';
import '../visits/visit_history_screen.dart';

/// Figma "Messages / Conversation": messages with one friend and their shared plan.
class ConversationScreen extends StatefulWidget {
  const ConversationScreen({super.key, required this.personId});

  final String personId;

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send() {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    context.read<AppState>().sendMessage(widget.personId, text);
    _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final person = app.person(widget.personId);
    final conversation = app.conversationWith(person.id);
    final planPark = conversation.sharedPlanParkId;
    final planTime = conversation.sharedPlanTime;
    return KappScreen(
      title: personAndDog(context, person),
      subtitle: context.t('conversation.repliesWithinDay'),
      children: [
        for (final message in conversation.messages) _Bubble(message: message, author: person.name),
        if (planPark != null && planTime != null)
          ListRow(
            icon: KappIcons.calendar,
            title: context.t('conversation.sharedPlan'),
            subtitle: '${visitDay(context, planTime)} ${context.format.time(planTime)} · ${app.park(planPark).name}',
            // `go`, not `push`: see VisitPlannedScreen.
            onTap: () => context.go(Routes.park(planPark)),
          ),
      ],
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          KappTextField(
            label: context.t('conversation.message'),
            hint: context.t('conversation.hint'),
            controller: _text,
          ),
          const SizedBox(height: KappSpace.s12),
          KappButton(label: context.t('conversation.send'), onPressed: _send),
        ],
      ),
    );
  }
}

/// One message: the friend's on a white card, the user's own on a tinted one.
class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.author});

  final Message message;
  final String author;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final time = context.format.time(message.time);
    final meta = message.fromMe ? '${context.t('conversation.you')} · $time' : '$author · $time';
    return Container(
      padding: const EdgeInsets.all(KappSpace.s16),
      margin: EdgeInsets.only(left: message.fromMe ? 24 : 0, right: message.fromMe ? 0 : 24),
      decoration: BoxDecoration(
        color: message.fromMe ? c.soft : c.surface,
        borderRadius: KappRadius.card,
        border: message.fromMe ? null : Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!message.fromMe) ...[Text(meta, style: KappText.label), const SizedBox(height: 4)],
          Text(message.text, style: KappText.body.copyWith(color: message.fromMe ? c.text : c.muted)),
          if (message.fromMe) ...[
            const SizedBox(height: 4),
            Text(meta, style: KappText.caption.copyWith(color: c.muted)),
          ],
        ],
      ),
    );
  }
}
