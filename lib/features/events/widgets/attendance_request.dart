import 'package:material_ui/material_ui.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/events/events_api.dart';
import 'package:priota/features/events/models.dart';
import 'package:priota/l10n/theta/event_attendance.dart';

const attendanceNoteMax = 500;

/// The attendee's side of an invite-only event (`EventAttendanceRequest`),
/// in the RSVP button's place: "Anmod om at deltage" (with a note), a
/// pending request with "Træk anmodning tilbage", or a decline with the
/// organisers' message. A decline is final for the requester.
class EventAttendanceRequestView extends StatefulWidget {
  const EventAttendanceRequestView({
    super.key,
    required this.eventId,
    required this.request,
    required this.canRequest,
    this.question,
    required this.onChanged,
    this.onConflict,
  });

  final int eventId;

  /// `event.myAttendanceRequest`.
  final MyAttendanceRequest? request;

  /// `event.can.requestAttendance`.
  final bool canRequest;

  /// `event.requestQuestion`: asked above the note.
  final String? question;

  final void Function(AttendanceRequestState state) onChanged;

  /// The server said no (409/403): the caller reads the event again.
  final VoidCallback? onConflict;

  @override
  State<EventAttendanceRequestView> createState() =>
      _EventAttendanceRequestViewState();
}

class _EventAttendanceRequestViewState
    extends State<EventAttendanceRequestView> {
  bool _withdrawing = false;
  bool _withdrawn = false;
  String? _error;

  Future<void> _withdraw() async {
    final t = EventAttendanceMessages.of(context);
    setState(() {
      _withdrawing = true;
      _error = null;
    });
    try {
      final state = await AppScope.api(context)
          .withdrawAttendanceRequest(widget.eventId);
      if (!mounted) return;
      setState(() {
        _withdrawing = false;
        _withdrawn = true;
      });
      widget.onChanged(state);
    } on ApiException {
      if (!mounted) return;
      setState(() {
        _withdrawing = false;
        _error = t.somethingWentWrong;
      });
    }
  }

  Future<void> _openDialog() async {
    setState(() => _error = null);
    final result = await showDialog<Object>(
      context: context,
      builder: (_) =>
          _RequestDialog(eventId: widget.eventId, question: widget.question),
    );
    if (!mounted) return;
    if (result is AttendanceRequestState) {
      setState(() => _withdrawn = false);
      widget.onChanged(result);
    } else if (result == _conflict) {
      setState(
        () => _error = EventAttendanceMessages.of(context).requestConflict,
      );
      widget.onConflict?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = EventAttendanceMessages.of(context);
    final theme = Theme.of(context);
    final r = widget.request;
    final status = r?.status;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (status == 'pending' && r != null) ...[
                Text(t.pendingHeading, style: theme.textTheme.titleSmall),
                if (r.note != null && r.note!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(t.yourNote, style: muted),
                  Text(r.note!),
                ],
              ] else if (status == 'declined' && r != null) ...[
                Text(t.declinedHeading, style: theme.textTheme.titleSmall),
                if (r.responseMessage != null &&
                    r.responseMessage!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(t.messageFromOrganisers, style: muted),
                  Text(r.responseMessage!),
                ],
              ] else if (_withdrawn)
                Text(t.requestWithdrawn, style: muted),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (status == 'pending') ...[
          OutlinedButton(
            onPressed: _withdrawing ? null : _withdraw,
            child: Text(_withdrawing ? t.withdrawing : t.withdrawRequest),
          ),
          const SizedBox(height: 4),
          Text(t.otherEmailHint, style: muted),
        ] else if (status == null && widget.canRequest)
          FilledButton(onPressed: _openDialog, child: Text(t.requestToAttend)),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              _error!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
      ],
    );
  }
}

const _conflict = #conflict;

class _RequestDialog extends StatefulWidget {
  const _RequestDialog({required this.eventId, this.question});

  final int eventId;
  final String? question;

  @override
  State<_RequestDialog> createState() => _RequestDialogState();
}

class _RequestDialogState extends State<_RequestDialog> {
  final _note = TextEditingController();
  bool _pending = false;
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final t = EventAttendanceMessages.of(context);
    setState(() {
      _pending = true;
      _error = null;
    });
    final trimmed = _note.text.trim();
    try {
      final state = await AppScope.api(context).requestAttendance(
        widget.eventId,
        note: trimmed.isEmpty ? null : trimmed,
      );
      if (mounted) Navigator.pop(context, state);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.code == 'conflict' || e.code == 'forbidden') {
        Navigator.pop(context, _conflict);
        return;
      }
      setState(() {
        _pending = false;
        _error = t.somethingWentWrong;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = EventAttendanceMessages.of(context);
    return AlertDialog(
      title: Text(t.requestDialogTitle),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.requestDialogIntro),
            const SizedBox(height: 12),
            AttendanceNoteField(controller: _note, question: widget.question),
            if (_error != null)
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _pending ? null : () => Navigator.pop(context),
          child: Text(t.cancel),
        ),
        FilledButton(
          onPressed: _pending ? null : _send,
          child: Text(_pending ? t.sending : t.sendRequest),
        ),
      ],
    );
  }
}

/// The note to the organisers (≤ 500), under their question if they asked one.
class AttendanceNoteField extends StatelessWidget {
  const AttendanceNoteField({
    super.key,
    required this.controller,
    this.question,
    this.minLines = 3,
  });

  final TextEditingController controller;
  final String? question;
  final int minLines;

  @override
  Widget build(BuildContext context) {
    final t = EventAttendanceMessages.of(context);
    final q = question;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          q != null && q.isNotEmpty ? t.questionLabel(q) : t.noteLabel,
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 6),
        ValueListenableBuilder(
          valueListenable: controller,
          builder: (context, value, _) => TextField(
            controller: controller,
            minLines: minLines,
            maxLines: 8,
            maxLength: attendanceNoteMax,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              helperText: t.noteLimit(attendanceNoteMax),
              counterText: t.noteCount(value.text.length, attendanceNoteMax),
            ),
          ),
        ),
      ],
    );
  }
}
