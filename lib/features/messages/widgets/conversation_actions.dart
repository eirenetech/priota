import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/messages/messages_api.dart';
import 'package:priota/features/messages/models.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/dms_menu.dart';
import 'package:priota/ui/dialogs.dart';

/// Hours to mute for; null is until turned back on (`MUTE_CHOICES`).
const List<int?> kMuteChoices = [1, 8, 24, null];

/// "Slå lyd til (slået fra til 14.00)" for a muted conversation; null when
/// it is not muted (`useUnmuteLabel` upstream).
String? unmuteLabel(BuildContext context, Conversation c, {DateTime? now}) {
  final at = now ?? DateTime.now();
  if (!c.isMutedAt(at)) return null;
  final t = DmsMenuMessages.of(context);
  final until = c.mutedUntil;
  if (until == null) return t.unmute;
  final tag = appLocaleOf(context).intlTag;
  final sameDay =
      until.year == at.year && until.month == at.month && until.day == at.day;
  return t.unmuteUntil(
    DateFormat('HH.mm', tag).format(until),
    sameDay ? null : DateFormat('EEEE', tag).format(until),
  );
}

/// "Slå lyd fra" as its second step: the four durations. Returns true when
/// the conversation was muted.
Future<bool> pickMuteAndApply(BuildContext context, Conversation c) async {
  final t = DmsMenuMessages.of(context);
  final api = AppScope.api(context);
  // A sentinel for "until I turn it on", which is null in kMuteChoices.
  const forever = -1;
  final hours = await showModalBottomSheet<int>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(t.mute, style: Theme.of(ctx).textTheme.titleMedium),
          ),
          for (final h in kMuteChoices)
            ListTile(
              title: Text(t.muteFor(h)),
              onTap: () => Navigator.pop(ctx, h ?? forever),
            ),
        ],
      ),
    ),
  );
  if (hours == null || !context.mounted) return false;
  try {
    await api.mute(c.id, hours: hours == forever ? null : hours);
    return true;
  } catch (_) {
    if (context.mounted) showToast(context, t.muteFailed);
    return false;
  }
}

Future<bool> unmuteAndReport(BuildContext context, Conversation c) async {
  final t = DmsMenuMessages.of(context);
  try {
    await AppScope.api(context).unmute(c.id);
    return true;
  } catch (_) {
    if (context.mounted) showToast(context, t.muteFailed);
    return false;
  }
}

/// Forlad, after asking. True when left.
Future<bool> confirmAndLeave(BuildContext context, Conversation c) async {
  final t = DmsMenuMessages.of(context);
  final ok = await showConfirmDialog(
    context,
    title: t.leaveTitle,
    body: c.isGroup ? t.leaveBody : t.leaveBodyDirect,
    confirmLabel: t.leave,
    destructive: true,
  );
  if (!ok || !context.mounted) return false;
  try {
    await AppScope.api(context).leaveConversation(c.id);
    return true;
  } catch (_) {
    if (context.mounted) showToast(context, t.leaveFailed);
    return false;
  }
}

/// Bloker, after asking. True when blocked.
Future<bool> confirmAndBlock(
  BuildContext context,
  int userId,
  String? name,
) async {
  final t = DmsMenuMessages.of(context);
  final ok = await showConfirmDialog(
    context,
    title: t.blockTitle(name),
    body: t.blockBody(name),
    confirmLabel: t.block,
    destructive: true,
  );
  if (!ok || !context.mounted) return false;
  try {
    await AppScope.api(context).blockUser(userId);
    return true;
  } catch (_) {
    if (context.mounted) showToast(context, t.blockFailed);
    return false;
  }
}

/// "Navngiv samtalen": empty puts the participants' names back. Returns the
/// renamed conversation, or null.
Future<Conversation?> renameDialog(
  BuildContext context,
  Conversation c, {
  required String placeholder,
}) async {
  final t = DmsMenuMessages.of(context);
  final common = CommonMessages.of(context);
  final controller = TextEditingController(text: c.name ?? '');
  final name = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(t.nameDialog),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.nameIntro),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            autofocus: true,
            maxLength: 80,
            decoration: InputDecoration(
              labelText: t.nameField,
              hintText: placeholder,
            ),
            onSubmitted: (v) => Navigator.pop(ctx, v),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(common.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, controller.text),
          child: Text(common.save),
        ),
      ],
    ),
  );
  controller.dispose();
  if (name == null || !context.mounted) return null;
  final trimmed = name.trim();
  try {
    return await AppScope.api(
      context,
    ).renameConversation(c.id, trimmed.isEmpty ? null : trimmed);
  } catch (_) {
    if (context.mounted) showToast(context, t.renameFailed);
    return null;
  }
}
