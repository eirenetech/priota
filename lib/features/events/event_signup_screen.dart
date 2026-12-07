import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/events/event_detail_screen.dart'
    show viewerReadOnly;
import 'package:priota/features/events/event_format.dart';
import 'package:priota/features/events/events_api.dart';
import 'package:priota/features/events/models.dart';
import 'package:priota/features/events/widgets/attendance_request.dart';
import 'package:priota/features/events/widgets/event_bits.dart';
import 'package:priota/features/events/widgets/event_faq.dart';
import 'package:priota/features/events/widgets/event_map.dart';
import 'package:priota/features/events/widgets/organizers.dart';
import 'package:priota/features/events/widgets/signup_form.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/event_attendance.dart';
import 'package:priota/l10n/theta/event_signup.dart';
import 'package:priota/l10n/theta/events.dart';
import 'package:priota/l10n/theta/verification_gate.dart';
import 'package:priota/ui/rich_content.dart';
import 'package:priota/ui/states.dart';

/// `/begivenheder/[id]/tilmeld`: an event's sign-up page of its own, for
/// people who are not on Theta (`EventSignupPage`). The event, then the one
/// thing to do: the anonymous form, the RSVP for a signed-in member, a
/// request on an invite-only event, or why there is nothing to do.
class EventSignupScreen extends StatefulWidget {
  const EventSignupScreen({super.key, required this.eventId});

  final int eventId;

  @override
  State<EventSignupScreen> createState() => _EventSignupScreenState();
}

class _EventSignupScreenState extends State<EventSignupScreen> {
  ThetaEvent? _event;
  Object? _error;
  bool _loading = true;
  bool _joinSignupGroup = true;
  bool _signupClosed = false;
  bool _rsvpPending = false;
  String? _rsvpError;

  ApiClient get _api => AppScope.api(context);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() {
      _error = null;
      if (_event == null) _loading = true;
    });
    try {
      final e = await _api.event(widget.eventId);
      if (mounted) {
        setState(() {
          _event = e;
          _loading = false;
        });
      }
    } catch (err) {
      if (mounted) {
        setState(() {
          _error = err;
          _loading = false;
        });
      }
    }
  }

  Future<void> _signUp(ThetaEvent e, String status, bool joinGroup) async {
    final t = EventSignupMessages.of(context);
    final tco = CommonMessages.of(context);
    final ta = EventAttendanceMessages.of(context);
    setState(() {
      _rsvpPending = true;
      _rsvpError = null;
    });
    try {
      final s = await _api.setRsvp(e.id, status, joinGroup: joinGroup);
      if (!mounted) return;
      setState(() {
        _rsvpPending = false;
        _event = e.withRsvp(s);
      });
      _load();
    } on ApiException catch (err) {
      if (!mounted) return;
      setState(() {
        _rsvpPending = false;
        _rsvpError = switch (err.code) {
          'eventAtCapacity' => t.full,
          'approvalRequired' => ta.approvalRequired,
          _ => tco.somethingWentWrongTryAgain,
        };
      });
      if (err.code == 'eventAtCapacity' || err.code == 'approvalRequired') {
        _load();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = EventSignupMessages.of(context);
    final te = EventsMessages.of(context);
    final tco = CommonMessages.of(context);
    final e = _event;
    Widget body;
    if (_loading) {
      body = const LoadingView();
    } else if (e == null) {
      final err = _error;
      final notFound = err is ApiException && err.code == 'notFound';
      body = notFound || err == null
          ? EmptyView(text: t.notFound, icon: Icons.event_busy_outlined)
          : Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(tco.somethingWentWrong),
                  TextButton(onPressed: _load, child: Text(tco.tryAgain)),
                ],
              ),
            );
    } else {
      body = LayoutBuilder(
        builder: (context, c) => ListView(
          padding:
              readablePadding(c.maxWidth, vertical: 16) +
              const EdgeInsets.symmetric(horizontal: 12),
          children: [
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  EventCover(url: e.coverUrl),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: _content(context, e),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                t.poweredBy,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(e?.title ?? te.eventTitle)),
      body: body,
    );
  }

  Widget _content(BuildContext context, ThetaEvent e) {
    final t = EventSignupMessages.of(context);
    final theme = Theme.of(context);
    final by = eventOrganizers(e).map((o) => o.name).join(', ');
    final date = eventFullDate(context, e.startsAt);
    final going = e.rsvpSummary.goingCount;
    final full = e.isFull;
    final href = locationHref(e.locationUrl);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EventDateBadge(date: e.startsAt, large: true),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (by.isNotEmpty)
                    Text(
                      t.organizedBy(by),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  if (e.inviteOnly) const EventInviteOnlyBadge(),
                  Semantics(
                    header: true,
                    child: Text(
                      e.title,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        EventInfoLine(
          icon: Icons.calendar_today_outlined,
          child: Text(
            date.isEmpty
                ? date
                : '${date[0].toUpperCase()}${date.substring(1)}',
          ),
        ),
        EventInfoLine(
          icon: Icons.schedule,
          child: Text(
            e.endsAt == null
                ? eventTime(context, e.startsAt)
                : '${eventTime(context, e.startsAt)} - ${eventTime(context, e.endsAt!)}',
          ),
        ),
        if (e.location != null && e.location!.isNotEmpty)
          EventInfoLine(
            icon: Icons.place_outlined,
            child: href == null
                ? Text(e.location!)
                : InkWell(
                    onTap: () => openLink(href),
                    child: Text(
                      e.location!,
                      style: TextStyle(color: theme.colorScheme.primary),
                    ),
                  ),
          ),
        if (e.point != null && e.address != null)
          Padding(
            padding: const EdgeInsets.only(left: 26),
            child: Text(e.address!, style: theme.textTheme.bodySmall),
          ),
        if (e.capacity != null && !full)
          EventInfoLine(
            icon: Icons.groups_outlined,
            child: Text(t.seatsLeft(e.capacity! - going)),
          ),
        if (e.point != null) EventMap(point: e.point!, address: e.address),
        if ((e.description ?? '').isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: BodyBlocksView(
              blocks: e.descriptionBlocks,
              fallbackText: e.description ?? '',
            ),
          ),
        if (e.faq.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: EventFaqView(faq: e.faq),
          ),
        const Divider(height: 40),
        _signup(context, e),
      ],
    );
  }

  /// `canSignUpSignedIn`: may answer, and has not already got the seat.
  bool _canSignUpSignedIn(ThetaEvent e) =>
      e.cap('rsvp') &&
      e.myRsvp != Rsvp.going &&
      !(e.myRsvp == Rsvp.interested && !e.cap('rsvpGoing'));

  Widget _signup(BuildContext context, ThetaEvent e) {
    final t = EventSignupMessages.of(context);
    final te = EventsMessages.of(context);
    final tg = VerificationGateMessages.of(context);
    final theme = Theme.of(context);
    final me = AppScope.of(context).me;
    final signedIn = me != null;
    final here = eventSignupPagePath(e.id);
    final myRsvp = e.myRsvp;
    final answered = myRsvp == Rsvp.going || myRsvp == Rsvp.interested;
    final offerSignupGroup = (e.signupGroup?.offerJoin ?? false) && !answered;
    final guest =
        viewerReadOnly(me) &&
        e.openSignup &&
        e.isPubliclyVisible &&
        !answered &&
        e.myAttendanceRequest == null;
    final seeEvent = TextButton(
      style: TextButton.styleFrom(padding: EdgeInsets.zero),
      onPressed: () => context.push(eventPath(e.id)),
      child: Text(t.seeEvent),
    );

    if (signedIn &&
        !guest &&
        (e.myAttendanceRequest != null || e.cap('requestAttendance'))) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SigningUpAs(label: t.signingUpAs),
          const SizedBox(height: 8),
          EventAttendanceRequestView(
            eventId: e.id,
            request: e.myAttendanceRequest,
            canRequest: e.cap('requestAttendance'),
            question: e.requestQuestion,
            onChanged: (_) => _load(),
            onConflict: _load,
          ),
          seeEvent,
        ],
      );
    }
    if (signedIn && !guest) {
      final can = _canSignUpSignedIn(e);
      final status = e.cap('rsvpGoing') ? Rsvp.going : Rsvp.interested;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (answered)
            Semantics(
              liveRegion: true,
              child: Text(
                myRsvp == Rsvp.going ? t.signedUp : t.youAreInterested,
                style: theme.textTheme.titleMedium,
              ),
            ),
          if (can) ...[
            if (!e.cap('rsvpGoing'))
              Text(t.full, style: theme.textTheme.titleSmall),
            if (offerSignupGroup && e.signupGroup != null)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _joinSignupGroup,
                onChanged: (v) => setState(() => _joinSignupGroup = v ?? false),
                title: Text(
                  e.signupGroup!.joinsAsRequest
                      ? te.alsoAskToJoinGroup(e.signupGroup!.name)
                      : te.alsoJoinGroup(e.signupGroup!.name),
                ),
              ),
            SigningUpAs(label: t.signingUpAs),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _rsvpPending
                  ? null
                  : () => _signUp(
                      e,
                      status,
                      offerSignupGroup && _joinSignupGroup,
                    ),
              child: Text(status == Rsvp.going ? t.submit : t.signUpInterested),
            ),
            if (_rsvpError != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  _rsvpError!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
          ] else if (!answered)
            Text(t.closed),
          seeEvent,
        ],
      );
    }
    if (!e.openSignup || _signupClosed) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.closed, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          if (!guest) HaveAccount(here: here),
        ],
      );
    }
    if (e.isFull) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.full, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          if (!guest) HaveAccount(here: here),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (guest)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(tg.guestSignupHint),
          ),
        EventSignupForm(
          eventId: e.id,
          signupGroup: e.signupGroup,
          here: here,
          inviteOnly: e.inviteOnly,
          account: guest && me != null
              ? (
                  email: me.email,
                  firstName: '${me.raw['firstName'] ?? ''}',
                  lastName: '${me.raw['lastName'] ?? ''}',
                )
              : null,
          onClosed: () => setState(() => _signupClosed = true),
        ),
      ],
    );
  }
}
