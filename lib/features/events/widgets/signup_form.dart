import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/events/events_api.dart';
import 'package:priota/features/events/models.dart';
import 'package:priota/l10n/rich.dart';
import 'package:priota/l10n/theta/auth.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/event_attendance.dart';
import 'package:priota/l10n/theta/event_signup.dart';
import 'package:priota/l10n/theta/events.dart';
import 'package:priota/ui/net_image.dart';

/// A message that is a sentence with links in it once ported (a [RichMsg]),
/// and a plain string until then.
RichMsg asRichMsg(Object msg) =>
    msg is RichMsg ? msg : RichMsg.plainText('$msg');

/// "Tilmeld dig" without an account (`EventSignupForm`): names and an
/// address, a confirmation link by mail. A guest (signed in, not yet
/// verified) gets their own details filled in, read-only.
class EventSignupForm extends StatefulWidget {
  const EventSignupForm({
    super.key,
    required this.eventId,
    required this.signupGroup,
    required this.here,
    this.inviteOnly = false,
    this.account,
    this.onClosed,
  });

  final int eventId;
  final EventSignupGroup? signupGroup;

  /// The page to come back to after "Log ind".
  final String here;
  final bool inviteOnly;

  /// A guest's own `{email, firstName, lastName}`.
  final ({String email, String firstName, String lastName})? account;

  /// The server said the sign-up is closed (404): the caller says so.
  final VoidCallback? onClosed;

  @override
  State<EventSignupForm> createState() => _EventSignupFormState();
}

class _EventSignupFormState extends State<EventSignupForm> {
  late final _first = TextEditingController(text: widget.account?.firstName);
  late final _last = TextEditingController(text: widget.account?.lastName);
  late final _email = TextEditingController(text: widget.account?.email);
  final _formKey = GlobalKey<FormState>();
  bool _joinGroup = true;
  bool _sent = false;
  bool _resent = false;
  bool _pending = false;
  String? _error;

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _send({required bool again}) async {
    if (!again && !(_formKey.currentState?.validate() ?? false)) return;
    final t = EventSignupMessages.of(context);
    final a = AuthMessages.of(context);
    setState(() {
      _pending = true;
      _error = null;
      _resent = false;
    });
    try {
      await AppScope.api(context).eventSignup(
        widget.eventId,
        firstName: _first.text.trim(),
        lastName: _last.text.trim(),
        email: _email.text.trim(),
        joinGroup: widget.signupGroup != null && _joinGroup,
      );
      if (!mounted) return;
      setState(() {
        _pending = false;
        _sent = true;
        _resent = again;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.code == 'notFound') widget.onClosed?.call();
      setState(() {
        _pending = false;
        _error = switch (e.code) {
          'eventAtCapacity' => t.full,
          'notFound' => t.closed,
          'validationFailed' => t.checkFields,
          'rateLimited' => t.rateLimited,
          _ => a.somethingWentWrong,
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = EventSignupMessages.of(context);
    final a = AuthMessages.of(context);
    final te = EventsMessages.of(context);
    final ta = EventAttendanceMessages.of(context);
    final theme = Theme.of(context);
    final errorLine = _error == null
        ? null
        : Text(_error!, style: TextStyle(color: theme.colorScheme.error));

    if (_sent) {
      return Semantics(
        liveRegion: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(a.checkEmail, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(t.emailSent(_email.text.trim())),
            if (_resent) Text(t.resent),
            ?errorLine,
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton(
                  onPressed: _pending ? null : () => _send(again: true),
                  child: Text(_pending ? a.sending : t.resend),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _sent = false;
                    _resent = false;
                    _error = null;
                  }),
                  child: Text(t.fixAddress),
                ),
              ],
            ),
          ],
        ),
      );
    }

    final group = widget.signupGroup;
    String? required(String? v) =>
        (v == null || v.trim().isEmpty) ? t.checkFields : null;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(t.formHeading, style: theme.textTheme.titleMedium),
          ),
          const SizedBox(height: 4),
          Text(t.formIntro),
          if (widget.inviteOnly) ...[
            const SizedBox(height: 8),
            Text(ta.signupInviteOnlyIntro),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _first,
                  autofillHints: const [AutofillHints.givenName],
                  decoration: InputDecoration(
                    labelText: a.firstNames,
                    border: const OutlineInputBorder(),
                  ),
                  validator: required,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _last,
                  autofillHints: const [AutofillHints.familyName],
                  decoration: InputDecoration(
                    labelText: a.lastNames,
                    border: const OutlineInputBorder(),
                  ),
                  validator: required,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _email,
            readOnly: widget.account != null,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: InputDecoration(
              labelText: a.email,
              border: const OutlineInputBorder(),
            ),
            validator: (v) =>
                v == null || !v.contains('@') ? t.checkFields : null,
            onFieldSubmitted: (_) => _send(again: false),
          ),
          if (group != null)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _joinGroup,
              onChanged: (v) => setState(() => _joinGroup = v ?? false),
              title: Text(
                group.joinsAsRequest
                    ? te.alsoAskToJoinGroup(group.name)
                    : te.alsoJoinGroup(group.name),
              ),
            ),
          if (errorLine != null) ...[const SizedBox(height: 8), errorLine],
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              onPressed: _pending ? null : () => _send(again: false),
              child: Text(_pending ? a.sending : t.submit),
            ),
          ),
          if (widget.account == null) ...[
            const SizedBox(height: 12),
            HaveAccount(here: widget.here, label: t.haveThetaUser),
          ],
          const SizedBox(height: 8),
          RichMessageText(
            asRichMsg(
              a.privacyNote(
                (String text) => RichSpan.link(text, '/privatlivspolitik'),
                (String text) => RichSpan.link(text, '/vilkaar-for-brug'),
              ),
            ),
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// "Har du allerede en Theta-bruger?" with "Log ind".
class HaveAccount extends StatelessWidget {
  const HaveAccount({super.key, required this.here, this.label});

  final String here;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final a = AuthMessages.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(child: Text(label ?? a.haveAccount)),
          OutlinedButton(
            onPressed: () => context.go(
              Uri(path: '/login', queryParameters: {'next': here}).toString(),
            ),
            child: Text(a.signIn),
          ),
        ],
      ),
    );
  }
}

/// "Du er ved at tilmelde dig som [face] Navn (Log ud)".
class SigningUpAs extends StatelessWidget {
  const SigningUpAs({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final auth = AppScope.of(context);
    final me = auth.me;
    if (me == null) return const SizedBox.shrink();
    final tco = CommonMessages.of(context);
    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(label),
        UserAvatar(avatar: me.avatar, name: me.name, size: 24),
        Text(me.name ?? me.email),
        TextButton(onPressed: auth.logout, child: Text('(${tco.signOut})')),
      ],
    );
  }
}
