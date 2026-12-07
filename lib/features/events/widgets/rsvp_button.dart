import 'package:material_ui/material_ui.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/events/events_api.dart';
import 'package:priota/features/events/models.dart';
import 'package:priota/l10n/theta/c_events.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/event_attendance.dart';

/// The RSVP button (`EventRsvpButton`): its face is the viewer's answer (or
/// "Tilmeld / Interesseret"), its menu the three answers. Picking the current
/// answer withdraws it. "Deltager" is disabled on a full event for whoever
/// does not already hold a seat (`can.rsvpGoing`). One answer at a time.
///
/// No optimistic state: the server's [RsvpState] goes to [onChanged].
class EventRsvpButton extends StatefulWidget {
  const EventRsvpButton({
    super.key,
    required this.eventId,
    required this.currentStatus,
    required this.canRsvpGoing,
    required this.onChanged,
    this.joinGroup = false,
    this.onRefused,
  });

  final int eventId;
  final String? currentStatus;

  /// `event.can.rsvpGoing`: false when the event is at capacity.
  final bool canRsvpGoing;

  /// "Bliv også medlem af …" is ticked: an answer joins the sign-up group.
  final bool joinGroup;

  final void Function(RsvpState state) onChanged;

  /// A refusal that changes what the page should offer (full, or
  /// invite-only and not on the list): the caller reads the event again.
  final VoidCallback? onRefused;

  @override
  State<EventRsvpButton> createState() => _EventRsvpButtonState();
}

class _EventRsvpButtonState extends State<EventRsvpButton> {
  bool _pending = false;
  String? _error;

  static IconData iconFor(String? status) => switch (status) {
    Rsvp.going => Icons.check,
    Rsvp.interested => Icons.star_outline,
    Rsvp.notGoing => Icons.close,
    _ => Icons.add,
  };

  static String labelFor(CEventsMessages t, String? status) => switch (status) {
    Rsvp.going => t.going,
    Rsvp.interested => t.interested,
    Rsvp.notGoing => t.notGoing,
    _ => t.signUp,
  };

  Future<void> _select(String value) async {
    if (_pending) return;
    final t = CEventsMessages.of(context);
    final tc = CommonMessages.of(context);
    final ta = EventAttendanceMessages.of(context);
    setState(() {
      _pending = true;
      _error = null;
    });
    try {
      final state = await AppScope.api(context).setRsvp(
        widget.eventId,
        value == widget.currentStatus ? null : value,
        joinGroup: widget.joinGroup,
      );
      if (!mounted) return;
      setState(() => _pending = false);
      widget.onChanged(state);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _pending = false;
        _error = switch (e.code) {
          'eventAtCapacity' => t.fullyBooked,
          'membershipRequired' => t.membershipRequired,
          'approvalRequired' => ta.approvalRequired,
          _ => tc.somethingWentWrongTryAgain,
        };
      });
      if (e.code == 'eventAtCapacity' || e.code == 'approvalRequired') {
        widget.onRefused?.call();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = CEventsMessages.of(context);
    final scheme = Theme.of(context).colorScheme;
    final current = widget.currentStatus;
    final (bg, fg) = switch (current) {
      Rsvp.going => (scheme.primary, scheme.onPrimary),
      Rsvp.interested => (scheme.tertiaryContainer, scheme.onTertiaryContainer),
      Rsvp.notGoing => (scheme.errorContainer, scheme.onErrorContainer),
      _ => (scheme.secondaryContainer, scheme.onSecondaryContainer),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        MenuAnchor(
          menuChildren: [
            for (final option in Rsvp.all) _option(context, t, option, current),
          ],
          builder: (context, controller, _) => FilledButton.icon(
            key: const ValueKey('rsvp-button'),
            style: FilledButton.styleFrom(
              backgroundColor: bg,
              foregroundColor: fg,
              minimumSize: const Size(0, 44),
            ),
            onPressed: _pending
                ? null
                : () => controller.isOpen
                      ? controller.close()
                      : controller.open(),
            icon: _pending
                ? const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(iconFor(current), size: 18),
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    labelFor(t, current),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.expand_more, size: 18),
              ],
            ),
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              _error!,
              style: TextStyle(color: scheme.error, fontSize: 12),
            ),
          ),
      ],
    );
  }

  Widget _option(
    BuildContext context,
    CEventsMessages t,
    String option,
    String? current,
  ) {
    // The seat-holder keeps their own option: pressing it withdraws.
    final full =
        option == Rsvp.going && !widget.canRsvpGoing && current != Rsvp.going;
    final hint = option == current
        ? t.removeHint
        : full
        ? t.fullyBookedHint
        : null;
    final item = MenuItemButton(
      leadingIcon: Icon(iconFor(option), size: 18),
      trailingIcon: hint == null
          ? null
          : Text(hint, style: Theme.of(context).textTheme.bodySmall),
      onPressed: full ? null : () => _select(option),
      child: Text(labelFor(t, option)),
    );
    return full ? Tooltip(message: t.fullyBooked, child: item) : item;
  }
}
