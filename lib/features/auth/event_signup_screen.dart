import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/auth/auth_api.dart';
import 'package:priota/features/auth/session.dart';
import 'package:priota/features/auth/widgets.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/auth.dart';
import 'package:priota/l10n/theta/event_attendance.dart';
import 'package:priota/l10n/theta/event_signup.dart';

/// `/tilmelding/:token?begivenhed=` (upstream `app/tilmelding/[token]`):
/// "Bekræft tilmelding". A BUTTON, NOT A REDIRECT: a mail scanner opens every
/// link first, and a page that confirmed on load would answer the event on
/// its behalf. The press activates a new account (or signs an existing one
/// in) and answers the event, then on to it.
class EventSignupConfirmScreen extends StatefulWidget {
  const EventSignupConfirmScreen({
    super.key,
    required this.token,
    this.eventId,
  });

  final String token;

  /// `?begivenhed=`: the public event, so the page can say which.
  final int? eventId;

  @override
  State<EventSignupConfirmScreen> createState() =>
      _EventSignupConfirmScreenState();
}

class _EventSignupConfirmScreenState extends State<EventSignupConfirmScreen> {
  Json? _event;
  String? _error;
  bool _gone = false;
  bool _loading = false;
  String? _closedAt;
  String? _requestedAt;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final id = widget.eventId;
    if (id != null && _event == null) {
      AppScope.api(context).get('/events/$id').then((res) {
        if (mounted && res.data is Json) {
          setState(() => _event = res.data as Json);
        }
      }, onError: (_) {});
    }
  }

  Future<void> _confirm() async {
    if (_loading) return;
    final t = EventSignupMessages.of(context);
    final a = AuthMessages.of(context);
    final auth = AppScope.read(context);
    setState(() {
      _error = null;
      _loading = true;
    });
    try {
      final result = await auth.api.redeemEventSignup(widget.token);
      await adoptSession(auth, result.session);
      final to = safeRedirect(result.redirect);
      if (!mounted) return;
      if (result.requestPending) {
        setState(() {
          _requestedAt = to;
          _loading = false;
        });
        return;
      }
      if (result.outcome == 'closed') {
        setState(() {
          _closedAt = to;
          _loading = false;
        });
        return;
      }
      goAfterSignIn(context, to);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _gone = e.code == 'gone';
        _loading = false;
        _error = switch (e.code) {
          'gone' => widget.eventId != null ? t.linkGone : t.linkGoneNoEvent,
          'rateLimited' => a.rateLimited,
          _ => a.somethingWentWrong,
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = EventSignupMessages.of(context);
    final a = AuthMessages.of(context);
    final ta = EventAttendanceMessages.of(context);
    final event = _event;
    final startsAt = DateTime.tryParse(
      '${event?['startsAt'] ?? ''}',
    )?.toLocal();
    final tag = appLocaleOf(context).intlTag;
    final eventPath = widget.eventId != null
        ? '/begivenheder/${widget.eventId}'
        : '/login';
    return AuthPage(
      children: [
        AuthHeading(t.confirmTitle),
        gap16,
        if (event != null) ...[
          Text(
            '${event['title'] ?? ''}',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          if (startsAt != null)
            Text(
              '${DateFormat.yMMMMEEEEd(tag).format(startsAt)} · ${DateFormat.Hm(tag).format(startsAt)}',
            ),
          gap16,
        ],
        if (_error != null) ...[ErrorLine(_error!), gap16],
        if (_requestedAt != null) ...[
          Text(
            ta.requestSentHeading,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          Text(ta.requestSentBody),
          gap16,
          PrimaryButton(
            label: _requestedAt!.startsWith('/begivenheder/')
                ? ta.toEvent
                : t.toFeed,
            onPressed: () => goAfterSignIn(context, _requestedAt!),
          ),
        ] else if (_closedAt != null) ...[
          Text(t.closedSignedIn),
          gap16,
          PrimaryButton(
            label: _closedAt!.startsWith('/begivenheder/')
                ? t.toEvent
                : t.toFeed,
            onPressed: () => goAfterSignIn(context, _closedAt!),
          ),
        ] else if (_gone)
          OutlinedButton(
            onPressed: () => goAfterSignIn(context, eventPath),
            child: Text(widget.eventId != null ? t.toEvent : a.signIn),
          )
        else ...[
          Text(t.confirmIntro),
          gap16,
          PrimaryButton(
            label: t.confirm,
            busyLabel: t.confirming,
            busy: _loading,
            onPressed: _confirm,
          ),
        ],
      ],
    );
  }
}
