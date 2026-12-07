import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/auth/widgets.dart';
import 'package:priota/features/onboarding/onboarding_api.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/c_mitid.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/invitations.dart';
import 'package:priota/l10n/theta/verification.dart';
import 'package:priota/l10n/theta/verification_explained.dart';
import 'package:priota/l10n/theta/verification_gate.dart';

/// The verification rule as this reader meets it (upstream
/// `useVerificationGate`): from `Me.verification`; null signed out.
VerificationRule? verificationRuleOf(BuildContext context) =>
    VerificationRule.ofMe(AppScope.of(context).me);

/// `/verificer?return=` for [returnTo].
String verifyHref(String returnTo) =>
    Uri(path: '/verificer', queryParameters: {'return': returnTo}).toString();

/// `formatRuleDate`: the rule's day, "1. marts 2027".
String formatRuleDate(BuildContext context, String day) {
  final date = DateTime.tryParse('${day}T00:00:00Z');
  if (date == null) return day;
  return DateFormat('d. MMMM y', appLocaleOf(context).intlTag).format(date);
}

/// The MitID button (upstream `MitidButton`): to `/verificer`, which says
/// how MitID works from here and opens it in the browser.
class MitidButton extends StatelessWidget {
  const MitidButton({super.key, required this.returnTo});

  final String returnTo;

  @override
  Widget build(BuildContext context) {
    final t = CMitidMessages.of(context);
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        // MitID's own blue, as upstream: a brand colour, not a theme one.
        backgroundColor: const Color(0xFF0060E6),
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(48),
      ),
      icon: const Icon(Icons.verified_user_outlined),
      onPressed: () => context.push(verifyHref(returnTo)),
      label: Text('MitID · ${t.verify}'), // i18n-ignore: "MitID" is a name
    );
  }
}

/// "Gruppen kræver du er verificeret" before an accept (OSO-1577).
class InvitationMitidAsk extends StatelessWidget {
  const InvitationMitidAsk({super.key, required this.here, this.title});

  final String here;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final t = InvitationsMessages.of(context);
    final c = CMitidMessages.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title ?? t.mitidRequiredTitle,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(t.mitidRequiredBody),
              ],
            ),
          ),
          TextButton(
            onPressed: () => context.push(verifyHref(here)),
            child: Text(c.verify),
          ),
        ],
      ),
    );
  }
}

/// A join kept until verified (upstream `HeldJoinNotice`).
class HeldJoinNotice extends StatelessWidget {
  const HeldJoinNotice({super.key, required this.returnTo});

  final String returnTo;

  @override
  Widget build(BuildContext context) {
    final t = VerificationGateMessages.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.heldTitle,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(t.heldBody),
              ],
            ),
          ),
        ),
        gap12,
        FilledButton(
          onPressed: () => context.push(verifyHref(returnTo)),
          child: Text(t.dmVerify),
        ),
      ],
    );
  }
}

/// "Har du ikke MitID?": ask for the video meeting with Theta (upstream
/// `VerificationRequestForm`), or say it has been asked for.
class VerificationRequestForm extends StatefulWidget {
  const VerificationRequestForm({super.key, this.existing});

  /// The open request from `GET /me/verification`, if one was read.
  final Json? existing;

  @override
  State<VerificationRequestForm> createState() =>
      _VerificationRequestFormState();
}

class _VerificationRequestFormState extends State<VerificationRequestForm> {
  final _reason = TextEditingController();
  bool _consent = false;
  bool _sending = false;
  String? _error;
  Json? _sent;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final t = VerificationGateMessages.of(context);
    final reason = _reason.text.trim();
    if (reason.isEmpty || !_consent || _sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final sent = await AppScope.api(
        context,
      ).requestVerificationMeeting(reason);
      if (mounted) setState(() => _sent = sent);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(
        () => _error = e.message.isNotEmpty ? e.message : t.requestFailed,
      );
    }
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = VerificationGateMessages.of(context);
    final sent = _sent ?? widget.existing;
    if (sent != null) {
      final at = DateTime.tryParse('${sent['createdAt'] ?? ''}')?.toLocal();
      return Semantics(
        liveRegion: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t.sentTitle,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(t.sentBody),
            if (at != null)
              msgText(
                t.sentOn(
                  DateFormat(
                    'd. MMMM y',
                    appLocaleOf(context).intlTag,
                  ).format(at),
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.requestIntro),
        gap12,
        LabeledField(
          controller: _reason,
          label: t.reasonLabel,
          maxLines: 3,
          maxLength: 1000,
          onChanged: (_) => setState(() {}),
        ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: _consent,
          onChanged: (v) => setState(() => _consent = v ?? false),
          title: Text(t.consentLabel),
        ),
        if (_error != null) ...[ErrorLine(_error!), gap8],
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(
            onPressed: _sending || _reason.text.trim().isEmpty || !_consent
                ? null
                : _send,
            child: Text(_sending ? t.sending : t.send),
          ),
        ),
      ],
    );
  }
}

/// Opens [VerificationRequestForm] in a dialog.
Future<void> showVerificationRequestDialog(BuildContext context) async {
  final t = VerificationGateMessages.of(context);
  Json? existing;
  try {
    existing = (await AppScope.api(context).myVerification()).request;
  } on ApiException {
    existing = null;
  }
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(t.requestTitle),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: VerificationRequestForm(existing: existing),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(CommonMessages.of(ctx).close),
        ),
      ],
    ),
  );
}

/// Whether a join into [group] is kept until verified (upstream
/// `useIsJoinKept`): asked of `GET /me/verification` only while the reader
/// is read-only.
class KeptJoinBuilder extends StatefulWidget {
  const KeptJoinBuilder({
    super.key,
    required this.group,
    required this.builder,
  });

  /// The group's id or slug.
  final String group;
  final Widget Function(BuildContext context, bool kept) builder;

  @override
  State<KeptJoinBuilder> createState() => _KeptJoinBuilderState();
}

class _KeptJoinBuilderState extends State<KeptJoinBuilder> {
  bool _kept = false;
  bool _asked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_asked) return;
    final rule = verificationRuleOf(context);
    if (rule == null || !rule.readOnly) return;
    _asked = true;
    AppScope.api(context).myVerification().then((v) {
      if (mounted) setState(() => _kept = v.keeps(widget.group));
    }, onError: (_) {});
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _kept);
}

/// "Hvorfor skal jeg verificere mig?" (upstream `VerificationWhy`), in a
/// dialog over the page that asked.
Future<void> showVerificationWhyDialog(BuildContext context) {
  final t = VerificationExplainedMessages.of(context);
  final items = [
    (t.why1Title, t.why1Body),
    (t.why2Title, t.why2Body),
    (t.why3Title, t.why3Body),
    (t.why4Title, t.why4Body),
  ];
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(t.whyHeading),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.whyIntro),
              for (final (title, body) in items) ...[
                gap12,
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(body),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(CommonMessages.of(ctx).close),
        ),
      ],
    ),
  );
}

/// "a, b og c": names joined as a sentence lists them.
String joinNames(BuildContext context, List<String> names) {
  if (names.length < 2) return names.join();
  final and = VerificationMessages.of(context).and;
  return '${names.sublist(0, names.length - 1).join(', ')} $and ${names.last}';
}
