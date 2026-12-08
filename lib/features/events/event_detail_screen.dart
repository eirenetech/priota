import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/events/event_discussion.dart';
import 'package:priota/features/events/event_form_screen.dart';
import 'package:priota/features/events/event_format.dart';
import 'package:priota/features/events/events_api.dart';
import 'package:priota/features/events/models.dart';
import 'package:priota/features/events/widgets/attendance_request.dart';
import 'package:priota/features/events/widgets/attendance_requests.dart';
import 'package:priota/features/events/widgets/event_bits.dart';
import 'package:priota/features/events/widgets/event_faq.dart';
import 'package:priota/features/events/widgets/event_map.dart';
import 'package:priota/features/events/widgets/members_only.dart';
import 'package:priota/features/events/widgets/organizers.dart';
import 'package:priota/features/events/widgets/removals.dart';
import 'package:priota/features/events/widgets/rsvp_button.dart';
import 'package:priota/features/events/widgets/signup_form.dart';
import 'package:priota/l10n/app/events.dart';
import 'package:priota/l10n/theta/c_calendar.dart';
import 'package:priota/l10n/theta/c_events.dart';
import 'package:priota/l10n/theta/c_share.dart';
import 'package:priota/l10n/theta/c_sign_in.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/event_attendance.dart';
import 'package:priota/l10n/theta/event_attendance_admin.dart';
import 'package:priota/l10n/theta/event_organizers.dart';
import 'package:priota/l10n/theta/event_signup.dart';
import 'package:priota/l10n/theta/events.dart';
import 'package:priota/l10n/theta/groupless_events.dart';
import 'package:priota/l10n/theta/lib.dart';
import 'package:priota/l10n/theta/verification_gate.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/net_image.dart';
import 'package:priota/ui/rich_content.dart';
import 'package:priota/ui/states.dart';
import 'package:priota/features/settings/panels.dart';
import 'package:priota/theme/skin_widgets.dart';

/// OSO-1577: signed in, but read-only until verified.
bool viewerReadOnly(Me? me) {
  final v = me?.raw['verification'];
  return v is Json && v['enforced'] == true && v['isVerified'] != true;
}

/// "Kun denne" or "Alle kommende", asked before an edit or a cancel of a
/// date in a series. Null: cancelled.
Future<SeriesScope?> askSeriesScope(
  BuildContext context, {
  required String title,
  bool destructive = false,
}) {
  final t = CEventsMessages.of(context);
  final scheme = Theme.of(context).colorScheme;
  final style = destructive
      ? FilledButton.styleFrom(
          backgroundColor: scheme.error,
          foregroundColor: scheme.onError,
        )
      : null;
  return showDialog<SeriesScope>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(CommonMessages.of(ctx).cancel),
        ),
        FilledButton(
          style: style,
          onPressed: () => Navigator.pop(ctx, 'one'),
          child: Text(t.seriesOnlyThis),
        ),
        FilledButton(
          style: style,
          onPressed: () => Navigator.pop(ctx, 'following'),
          child: Text(t.seriesFollowing),
        ),
      ],
    ),
  );
}

/// Copies the event's link (the sign-up page while open sign-up runs).
Future<void> shareEvent(BuildContext context, ThetaEvent e) async {
  final t = CShareMessages.of(context);
  try {
    await Clipboard.setData(ClipboardData(text: thetaUrl(eventSharePath(e))));
    if (context.mounted) showToast(context, t.linkCopied);
  } catch (_) {
    if (context.mounted) showToast(context, t.copyFailed);
  }
}

/// "Tilføj til kalender": the event as an .ics file, saved where the person
/// chooses (the web downloads it; a desktop app asks where).
Future<void> addEventToCalendar(BuildContext context, ThetaEvent e) async {
  final ics = eventIcsFor(context, e);
  final name = icsFilename(e.title, LibMessages.of(context).icsFallbackName);
  final saved = AppEventsMessages.of(context).calendarSaved;
  try {
    final uri = await FilePicker.saveFile(
      fileName: name,
      bytes: utf8.encode(ics),
      mimeType: 'text/calendar',
    );
    if (uri != null && context.mounted) showToast(context, saved);
  } catch (err) {
    if (context.mounted) showError(context, err);
  }
}

/// `/begivenheder/[id]`: the event, who is coming and its discussion.
class EventDetailScreen extends StatefulWidget {
  const EventDetailScreen({
    super.key,
    required this.eventId,
    this.initial,
    this.query = const {},
  });

  final int eventId;
  final ThetaEvent? initial;

  /// `?fane=anmodninger`, `?rediger=info|details|groups`, and the sign-up
  /// outcome `?tilmelding=going|interested|closed&velkommen=1`.
  final Map<String, String> query;

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  ThetaEvent? _event;
  Object? _error;
  bool _loading = true;
  List<GroupSummary>? _hostGroups;
  bool _bannerDismissed = false;
  bool _joinSignupGroup = true;
  bool _signupClosed = false;
  bool _askedEdit = false;

  /// Bumped whenever who is coming may have changed: the sheet reloads.
  int _attendeesVersion = 0;

  ApiClient get _api => AppScope.api(context);

  @override
  void initState() {
    super.initState();
    _event = widget.initial;
    _loading = widget.initial == null;
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (_event == null) setState(() => _loading = true);
    try {
      final e = await _api.event(widget.eventId);
      if (!mounted) return;
      setState(() {
        _event = e;
        _error = null;
        _loading = false;
        _hostGroups = null;
        _attendeesVersion++;
      });
      _maybeOpenEditor(e);
      _markRead(e);
    } catch (err) {
      if (!mounted) return;
      if (err is ApiException && err.code == 'notFound') {
        // A 404 is the answer: deleted, never there, or not this viewer's.
        // The hosting groups may still be named to them.
        List<GroupSummary> hosts = const [];
        try {
          hosts = await _api.eventHostGroups(widget.eventId);
        } catch (_) {}
        if (!mounted) return;
        setState(() {
          _event = null;
          _error = err;
          _hostGroups = hosts;
          _loading = false;
        });
        return;
      }
      setState(() {
        _error = err;
        _loading = false;
      });
    }
  }

  bool _markedRead = false;

  /// Opening the event reads its notifications, when there are unread ones.
  void _markRead(ThetaEvent e) {
    final auth = AppScope.read(context);
    final unread = auth.me?.badges.unreadNotificationCount ?? 0;
    if (_markedRead || unread == 0) return;
    _markedRead = true;
    _api
        .markEventNotificationsRead(e.id)
        .then((_) => auth.refreshMe())
        .catchError((_) {});
  }

  void _maybeOpenEditor(ThetaEvent e) {
    final asked = widget.query['rediger'];
    if (_askedEdit || asked == null) return;
    _askedEdit = true;
    if (!e.cap('edit')) return;
    if (asked == 'groups' && !e.cap('manageEditors')) return;
    if (const ['info', 'details', 'groups'].contains(asked)) _edit(e);
  }

  Future<void> _edit(ThetaEvent e) async {
    final updated = await Navigator.of(context).push<ThetaEvent>(
      MaterialPageRoute(builder: (_) => EventFormScreen(editEvent: e)),
    );
    if (updated != null && mounted) {
      setState(() => _event = updated);
      _load();
    }
  }

  Future<void> _delete(ThetaEvent e) async {
    final t = EventsMessages.of(context);
    final tce = CEventsMessages.of(context);
    SeriesScope? scope;
    if (e.series != null) {
      scope = await askSeriesScope(
        context,
        title: tce.seriesDeleteTitle,
        destructive: true,
      );
      if (scope == null) return;
    } else {
      final ok = await showConfirmDialog(
        context,
        title: t.deleteTitle,
        confirmLabel: t.delete,
        destructive: true,
      );
      if (!ok) return;
    }
    if (!mounted) return;
    try {
      await _api.deleteEvent(e.id, scope: scope);
      if (mounted) context.go('/begivenheder');
    } catch (err) {
      if (mounted) showError(context, err);
    }
  }

  Future<void> _setMuted(ThetaEvent e) async {
    final t = EventOrganizersMessages.of(context);
    final muted = !e.muted;
    try {
      await _api.setEventMuted(e.id, muted: muted);
      if (!mounted) return;
      showToast(context, muted ? t.muted : t.unmuted);
      _load();
    } on ApiException catch (err) {
      if (mounted) {
        showToast(context, err.message.isNotEmpty ? err.message : t.muteFailed);
      }
    }
  }

  void _applyRsvp(RsvpState s) {
    final e = _event;
    if (e == null) return;
    // Shown at once; the re-read brings the faces and the sheet with it.
    setState(() => _event = e.withRsvp(s));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final t = EventsMessages.of(context);
    final e = _event;
    final signedIn = AppScope.of(context).me != null;

    if (e == null) {
      return Scaffold(
        appBar: AppBar(title: Text(t.eventTitle)),
        body: _loading
            ? const LoadingView()
            : _hostGroups != null
            ? (_hostGroups!.isEmpty
                  ? EmptyView(text: t.notFound, icon: Icons.event_busy_outlined)
                  : LayoutBuilder(
                      builder: (context, c) => ListView(
                        padding:
                            readablePadding(c.maxWidth, vertical: 24) +
                            const EdgeInsets.symmetric(horizontal: 12),
                        children: [
                          EventMembersOnly(
                            eventId: widget.eventId,
                            groups: _hostGroups!,
                            signedIn: signedIn,
                            onMember: _load,
                          ),
                        ],
                      ),
                    ))
            : ErrorView(error: _error ?? t.notFound, onRetry: _load),
      );
    }

    final tc = CCalendarMessages.of(context);
    final ta = AppEventsMessages.of(context);
    final to = EventOrganizersMessages.of(context);
    return Scaffold(
      appBar: AppBar(
        title: barTitle(
          context,
          Text(e.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        actions: [
          DesktopRefreshButton(onPressed: _load),
          IconButton(
            tooltip: t.share,
            icon: const Icon(Icons.share_outlined),
            onPressed: () => shareEvent(context, e),
          ),
          IconButton(
            tooltip: tc.addToCalendar,
            icon: const Icon(Icons.event_available_outlined),
            onPressed: () => addEventToCalendar(context, e),
          ),
          if (e.cap('edit'))
            IconButton(
              tooltip: t.editEvent,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _edit(e),
            ),
          if (signedIn || e.cap('delete'))
            PopupMenuButton<String>(
              tooltip: signedIn ? to.eventActions : ta.moreActions,
              onSelected: (v) => switch (v) {
                'mute' => _setMuted(e),
                'delete' => _delete(e),
                _ => null,
              },
              itemBuilder: (_) => [
                if (signedIn)
                  PopupMenuItem(
                    value: 'mute',
                    child: Text(e.muted ? to.unmute : to.mute),
                  ),
                if (e.cap('delete'))
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      t.delete,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, c) => RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: isStudio(context)
                ? pagePadding(context, c.maxWidth)
                : readablePadding(c.maxWidth, vertical: 12) +
                      const EdgeInsets.symmetric(horizontal: 12),
            children: [
              ?_signupBanner(context),
              if (!context.skin.isClassic) _hero(context, e),
              _mainCard(context, e, signedIn),
              if ((e.description?.isNotEmpty ?? false) || e.cap('edit'))
                _section(
                  context,
                  title: t.details,
                  action: e.cap('edit')
                      ? IconButton(
                          tooltip: t.editDetails,
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          onPressed: () => _edit(e),
                        )
                      : null,
                  child: (e.description?.isEmpty ?? true)
                      ? Text(
                          CEventsMessages.of(context).descriptionPlaceholder,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                        )
                      : BodyBlocksView(
                          blocks: e.descriptionBlocks,
                          fallbackText: e.description ?? '',
                        ),
                ),
              if (e.faq.isNotEmpty)
                _panel(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: EventFaqView(faq: e.faq),
                  ),
                ),
              if (!e.groupless)
                _section(
                  context,
                  title: t.groups,
                  action: e.cap('manageEditors')
                      ? IconButton(
                          tooltip: t.editGroups,
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          onPressed: () => _edit(e),
                        )
                      : null,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final g in e.groups)
                        ActionChip(
                          avatar: const Icon(Icons.groups_outlined, size: 16),
                          label: Text(g.name),
                          onPressed: () => context.push('/grupper/${g.slug}'),
                        ),
                    ],
                  ),
                ),
              _section(
                context,
                title: t.attendees,
                child: EventAttendees(
                  key: ValueKey('attendees-${e.id}'),
                  event: e,
                  version: _attendeesVersion,
                  initialTab: widget.query['fane'] == 'anmodninger'
                      ? AttendeeTab.requests
                      : AttendeeTab.going,
                  onChanged: _load,
                ),
              ),
              _panel(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: EventDiscussionView(
                    key: ValueKey(
                      'discussion-${e.id}-${e.cap('readDiscussion')}',
                    ),
                    event: e,
                    onPosted: _load,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget? _signupBanner(BuildContext context) {
    final outcome = widget.query['tilmelding'];
    if (_bannerDismissed ||
        !const ['going', 'interested', 'closed'].contains(outcome)) {
      return null;
    }
    final t = EventSignupMessages.of(context);
    final welcome = widget.query['velkommen'] == '1';
    final headline = switch (outcome) {
      'going' => welcome ? t.signedUpWelcome : t.signedUp,
      'interested' => t.becameFull,
      _ => t.closedNotice,
    };
    return _panel(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      headline,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    if (welcome && outcome != 'going') Text(t.welcome),
                    if (welcome)
                      TextButton(
                        style: TextButton.styleFrom(padding: EdgeInsets.zero),
                        onPressed: () => context.push('/velkommen'),
                        child: Text(t.getStarted),
                      ),
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: t.dismiss,
              icon: const Icon(Icons.close),
              onPressed: () => setState(() => _bannerDismissed = true),
            ),
          ],
        ),
      ),
    );
  }

  /// A card in Klassisk; a glass or paper panel in the studio skins.
  Widget _panel({required Widget child, bool clip = false}) {
    if (context.skin.isClassic) {
      return Card(
        margin: const EdgeInsets.only(bottom: 12),
        clipBehavior: clip ? Clip.antiAlias : null,
        child: child,
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SkinPanel(child: child),
    );
  }

  /// The studio skins open with the event as a featured card: the skin's
  /// illustration, the date, the title, when and where.
  Widget _hero(BuildContext context, ThetaEvent e) {
    final time = e.endsAt == null
        ? eventTime(context, e.startsAt)
        : '${eventTime(context, e.startsAt)} - ${eventTime(context, e.endsAt!)}';
    final where = e.location?.trim() ?? '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SkinHero(
        label: eventFullDate(context, e.startsAt),
        title: e.title,
        subtitle: where.isEmpty ? time : '$time · $where',
      ),
    );
  }

  Widget _section(
    BuildContext context, {
    required String title,
    Widget? action,
    required Widget child,
  }) {
    return _panel(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),
                ?action,
              ],
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }

  Widget _mainCard(BuildContext context, ThetaEvent e, bool signedIn) {
    final t = EventsMessages.of(context);
    final theme = Theme.of(context);
    final href = locationHref(e.locationUrl);
    final series = seriesLine(context, e, (d) => eventShortDate(context, d));
    return _panel(
      clip: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (context.skin.isClassic || e.coverUrl != null)
            EventCover(url: e.coverUrl),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      eventFullDate(context, e.startsAt),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    if (e.isPubliclyVisible) const EventPublicBadge(),
                    if (e.inviteOnly) const EventInviteOnlyBadge(),
                  ],
                ),
                const SizedBox(height: 4),
                // The studio skins show the title in the hero above.
                if (context.skin.isClassic)
                  Semantics(
                    header: true,
                    child: SelectableText(
                      e.title,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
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
                if (series != null)
                  EventInfoLine(icon: Icons.repeat, child: Text(series)),
                if (e.location != null && e.location!.isNotEmpty)
                  EventInfoLine(
                    icon: Icons.place_outlined,
                    child: href == null
                        ? Text(e.location!)
                        : InkWell(
                            onTap: () => openLink(href),
                            child: Text(
                              e.location!,
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                  ),
                if (e.point != null && e.address != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 26, top: 2),
                    child: Text(e.address!, style: theme.textTheme.bodySmall),
                  ),
                if (e.capacity != null && e.capacity! > 0)
                  EventInfoLine(
                    icon: Icons.groups_outlined,
                    child: Text(t.seats(e.rsvpSummary.goingCount, e.capacity!)),
                  ),
                if (e.point != null)
                  EventMap(point: e.point!, address: e.address),
                EventOrganizersView(event: e),
                const Divider(height: 32),
                _rsvpBlock(context, e, signedIn),
                if (e.cap('edit') && e.openSignup) _signupPageBox(context, e),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _rsvpBlock(BuildContext context, ThetaEvent e, bool signedIn) {
    final t = EventsMessages.of(context);
    final ts = EventSignupMessages.of(context);
    final ta = EventAttendanceMessages.of(context);
    final tg = GrouplessEventsMessages.of(context);
    final tv = VerificationGateMessages.of(context);
    final theme = Theme.of(context);
    final me = AppScope.of(context).me;
    final current = e.myRsvp;
    final canRsvp = e.cap('rsvp');
    final full = e.isFull;
    final answered = current == Rsvp.going || current == Rsvp.interested;
    final guest =
        viewerReadOnly(me) &&
        e.openSignup &&
        e.isPubliclyVisible &&
        current == null &&
        e.myAttendanceRequest == null &&
        !e.viewerRemoved;
    final anonymousSignup = (!signedIn || guest) && e.openSignup;
    final offerSignupGroup =
        signedIn && canRsvp && (e.signupGroup?.offerJoin ?? false) && !answered;

    Widget? action;
    if (anonymousSignup && !full) {
      action = null; // the form below stands in
    } else if (!signedIn) {
      action = FilledButton.icon(
        onPressed: () => context.go(
          Uri(
            path: '/login',
            queryParameters: {'next': eventPath(e.id)},
          ).toString(),
        ),
        icon: const Icon(Icons.login),
        label: Text(t.signInToRsvp),
      );
    } else if (e.viewerRemoved) {
      action = Text(tg.youWereRemoved);
    } else if (e.myAttendanceRequest != null || e.cap('requestAttendance')) {
      action = EventAttendanceRequestView(
        eventId: e.id,
        request: e.myAttendanceRequest,
        canRequest: e.cap('requestAttendance'),
        question: e.requestQuestion,
        onChanged: (_) => _load(),
        onConflict: _load,
      );
    } else if (canRsvp) {
      action = Wrap(
        spacing: 12,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          EventRsvpButton(
            eventId: e.id,
            currentStatus: current,
            canRsvpGoing: e.cap('rsvpGoing'),
            joinGroup: offerSignupGroup && _joinSignupGroup,
            onChanged: _applyRsvp,
            onRefused: _load,
          ),
          if (e.inviteOnly && !answered) Text(ta.youAreInvited),
        ],
      );
    } else {
      action = OutlinedButton.icon(
        onPressed: () =>
            showJoinGroupsDialog(context, groups: e.groups, onMember: _load),
        icon: const Icon(Icons.person_add_alt),
        label: Text(t.joinToRsvp),
      );
    }

    final s = e.rsvpSummary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (anonymousSignup && full)
              Text(ts.full, style: theme.textTheme.titleSmall),
            ?action,
            Wrap(
              spacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (e.goingAvatars.isNotEmpty)
                  AvatarRow(
                    users: e.goingAvatars,
                    max: 12,
                    onTap: (u) => context.push('/profil/${u.id}'),
                  ),
                _count(Icons.check, attendeeCountLabel(context, s.goingCount)),
                if (s.interestedCount > 0)
                  _count(
                    Icons.star_outline,
                    interestedCountLabel(context, s.interestedCount),
                  ),
              ],
            ),
          ],
        ),
        if (offerSignupGroup && e.signupGroup != null && !guest)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _joinSignupGroup,
            onChanged: (v) => setState(() => _joinSignupGroup = v ?? false),
            title: Text(
              e.signupGroup!.joinsAsRequest
                  ? t.alsoAskToJoinGroup(e.signupGroup!.name)
                  : t.alsoJoinGroup(e.signupGroup!.name),
            ),
          ),
        if (guest && !full && !_signupClosed)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(tv.guestSignupHint),
          ),
        if ((!signedIn || guest) && _signupClosed)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Semantics(
              liveRegion: true,
              child: Text(ts.closed, style: theme.textTheme.titleSmall),
            ),
          )
        else if (anonymousSignup && !full && (!signedIn || guest))
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: EventSignupForm(
              eventId: e.id,
              signupGroup: e.signupGroup,
              here: eventPath(e.id),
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
          ),
      ],
    );
  }

  Widget _count(IconData icon, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 16),
      const SizedBox(width: 4),
      Flexible(child: Text(label)),
    ],
  );

  Widget _signupPageBox(BuildContext context, ThetaEvent e) {
    final ts = EventSignupMessages.of(context);
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(ts.pageHeading, style: theme.textTheme.titleSmall),
          Text(ts.pageHint, style: theme.textTheme.bodySmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () async {
                  final copied = CShareMessages.of(context);
                  try {
                    await Clipboard.setData(
                      ClipboardData(text: thetaUrl(eventSignupPagePath(e.id))),
                    );
                    if (context.mounted) showToast(context, copied.linkCopied);
                  } catch (_) {
                    if (context.mounted) showToast(context, copied.copyFailed);
                  }
                },
                icon: const Icon(Icons.share_outlined, size: 16),
                label: Text(ts.sharePage),
              ),
              TextButton(
                onPressed: () => context.push(eventSignupPagePath(e.id)),
                child: Text(ts.openPage),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

enum AttendeeTab { going, interested, requests, removed }

/// The "Deltagere" card: who is going or interested (signed in, and only
/// where the sheet is theirs to read), the organisers' requests and the
/// people taken off an event with no group.
class EventAttendees extends StatefulWidget {
  const EventAttendees({
    super.key,
    required this.event,
    required this.version,
    required this.onChanged,
    this.initialTab = AttendeeTab.going,
  });

  final ThetaEvent event;

  /// Bumped by the page when who is coming may have changed.
  final int version;
  final VoidCallback onChanged;
  final AttendeeTab initialTab;

  @override
  State<EventAttendees> createState() => _EventAttendeesState();
}

class _EventAttendeesState extends State<EventAttendees> {
  late AttendeeTab _tab = widget.initialTab;
  final _people = <EventRsvp>[];
  String? _cursor;
  bool _hasMore = false;
  bool _loading = false;
  bool _loadingMore = false;
  ApiException? _error;
  int _generation = 0;

  ThetaEvent get e => widget.event;

  bool get _signedIn => AppScope.read(context).me != null;

  bool get _canSeeInside => e.cap('readDiscussion');

  /// Invite-only: the sheet is for its editors and those going or interested.
  bool get _hidden =>
      e.inviteOnly &&
      !e.cap('manageAttendance') &&
      e.myRsvp != Rsvp.going &&
      e.myRsvp != Rsvp.interested;

  bool get _listTab =>
      _tab == AttendeeTab.going || _tab == AttendeeTab.interested;

  @override
  void initState() {
    super.initState();
    if (_tab == AttendeeTab.requests && !e.cap('manageAttendance')) {
      _tab = AttendeeTab.going;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void didUpdateWidget(covariant EventAttendees old) {
    super.didUpdateWidget(old);
    if (old.version != widget.version) _load();
  }

  Future<void> _load({bool more = false}) async {
    if (!_listTab || !_signedIn || !_canSeeInside || _hidden) {
      setState(() {
        _people.clear();
        _error = null;
      });
      return;
    }
    final gen = more ? _generation : ++_generation;
    setState(() {
      if (more) {
        _loadingMore = true;
      } else {
        _loading = true;
        _error = null;
      }
    });
    try {
      final page = await AppScope.api(context).eventRsvps(
        e.id,
        status: _tab == AttendeeTab.going ? Rsvp.going : Rsvp.interested,
        cursor: more ? _cursor : null,
      );
      if (!mounted || gen != _generation) return;
      setState(() {
        if (!more) _people.clear();
        _people.addAll(page.items);
        _cursor = page.nextCursor;
        _hasMore = page.hasMore && page.nextCursor != null;
        _loading = false;
        _loadingMore = false;
      });
    } on ApiException catch (err) {
      if (!mounted || gen != _generation) return;
      setState(() {
        _loading = false;
        _loadingMore = false;
        if (!more) _error = err;
      });
    }
  }

  void _select(AttendeeTab tab) {
    setState(() => _tab = tab);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final t = EventsMessages.of(context);
    final ta = EventAttendanceMessages.of(context);
    final tad = EventAttendanceAdminMessages.of(context);
    final tg = GrouplessEventsMessages.of(context);
    final s = e.rsvpSummary;
    final tabs = <(AttendeeTab, String)>[
      (AttendeeTab.going, t.goingTab(s.goingCount)),
      (AttendeeTab.interested, t.interestedTab(s.interestedCount)),
      if (e.cap('manageAttendance'))
        (
          AttendeeTab.requests,
          tad.requestsToJoinTab(e.pendingRequestCount ?? 0),
        ),
      if (e.cap('removeAttendees')) (AttendeeTab.removed, tg.removedTab),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final (tab, label) in tabs)
              ChoiceChip(
                label: Text(label),
                selected: _tab == tab,
                onSelected: (_) => _select(tab),
              ),
          ],
        ),
        const SizedBox(height: 12),
        _body(context, t, ta),
        if (_listTab && _hasMore)
          Center(
            child: TextButton(
              onPressed: _loadingMore ? null : () => _load(more: true),
              child: Text(_loadingMore ? t.loading : t.showMore),
            ),
          ),
      ],
    );
  }

  Widget _note(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Center(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(color: Theme.of(context).colorScheme.outline),
      ),
    ),
  );

  Widget _body(
    BuildContext context,
    EventsMessages t,
    EventAttendanceMessages ta,
  ) {
    switch (_tab) {
      case AttendeeTab.requests:
        return EventAttendanceRequestsView(
          event: e,
          onDecided: widget.onChanged,
        );
      case AttendeeTab.removed:
        return EventRemovedList(eventId: e.id, onChanged: widget.onChanged);
      case AttendeeTab.going:
      case AttendeeTab.interested:
        break;
    }
    if (!_canSeeInside) {
      return _note(
        context,
        e.inviteOnly ? ta.attendeesForInvited : t.attendeesForParticipants,
      );
    }
    final signedOut = !_signedIn || (_error?.isUnauthenticated ?? false);
    if (signedOut) {
      final what = _tab == AttendeeTab.going
          ? t.signInToSeeGoing
          : t.signInToSeeInterested;
      return Center(
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TextButton(
              onPressed: () => context.go(
                Uri(
                  path: '/login',
                  queryParameters: {'next': eventPath(e.id)},
                ).toString(),
              ),
              child: Text(CommonMessages.of(context).signIn),
            ),
            Text(CSignInMessages.of(context).toSee(what)),
          ],
        ),
      );
    }
    final refused =
        _hidden || _error?.code == 'forbidden' || _error?.code == 'notFound';
    if (refused) return _note(context, ta.attendeesForInvited);
    if (_loading) return const LoadingView();
    if (_error != null) return ErrorView(error: _error!, onRetry: _load);
    if (_people.isEmpty) {
      return _note(
        context,
        _tab == AttendeeTab.going ? t.noGoing : t.noInterested,
      );
    }
    final myId = AppScope.of(context).me?.id;
    return Column(
      children: [
        for (final p in _people)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: UserAvatar(avatar: p.user.avatar, name: p.user.name),
            title: Text(p.user.displayName),
            onTap: () => context.push('/profil/${p.user.id}'),
            trailing: p.user.id == myId
                ? null
                : e.cap('removeAttendees')
                ? (p.user.id == e.createdBy?.id
                      ? null
                      : RemoveFromEventButton(
                          eventId: e.id,
                          user: p.user,
                          onRemoved: widget.onChanged,
                        ))
                : e.cap('manageAttendance')
                ? RemoveAttendeeButton(
                    eventId: e.id,
                    user: p.user,
                    onRemoved: widget.onChanged,
                  )
                : null,
          ),
      ],
    );
  }
}
