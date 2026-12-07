import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/events/events_api.dart';
import 'package:priota/features/events/models.dart';
import 'package:priota/l10n/theta/groupless_events.dart';
import 'package:priota/ui/net_image.dart';

/// "Fjern fra begivenheden" (an event with no group): asked first. Their
/// answer goes, and until it is undone under "Fjernet" they cannot answer
/// again or read the discussion.
class RemoveFromEventButton extends StatelessWidget {
  const RemoveFromEventButton({
    super.key,
    required this.eventId,
    required this.user,
    required this.onRemoved,
  });

  final int eventId;
  final UserSummary user;
  final VoidCallback onRemoved;

  @override
  Widget build(BuildContext context) {
    final t = GrouplessEventsMessages.of(context);
    final name = user.name ?? '';
    return IconButton(
      tooltip: t.removeNamed(name),
      icon: const Icon(Icons.close, size: 18),
      onPressed: () => showDialog<void>(
        context: context,
        builder: (_) =>
            _RemoveDialog(eventId: eventId, user: user, onRemoved: onRemoved),
      ),
    );
  }
}

class _RemoveDialog extends StatefulWidget {
  const _RemoveDialog({
    required this.eventId,
    required this.user,
    required this.onRemoved,
  });

  final int eventId;
  final UserSummary user;
  final VoidCallback onRemoved;

  @override
  State<_RemoveDialog> createState() => _RemoveDialogState();
}

class _RemoveDialogState extends State<_RemoveDialog> {
  bool _pending = false;
  String? _error;

  Future<void> _remove() async {
    final t = GrouplessEventsMessages.of(context);
    setState(() {
      _pending = true;
      _error = null;
    });
    try {
      await AppScope.api(
        context,
      ).setEventRemoval(widget.eventId, widget.user.id, removed: true);
      if (!mounted) return;
      Navigator.pop(context);
      widget.onRemoved();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _pending = false;
        _error = e.message.isNotEmpty ? e.message : t.failed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = GrouplessEventsMessages.of(context);
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(t.removeTitle(widget.user.name ?? '')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.removeBody),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: TextStyle(color: scheme.error)),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _pending ? null : () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
          ),
          onPressed: _pending ? null : _remove,
          child: Text(_pending ? t.removing : t.removeFromEvent),
        ),
      ],
    );
  }
}

/// "Fjernet": the people taken off, each with its undo.
class EventRemovedList extends StatefulWidget {
  const EventRemovedList({
    super.key,
    required this.eventId,
    required this.onChanged,
  });

  final int eventId;
  final VoidCallback onChanged;

  @override
  State<EventRemovedList> createState() => _EventRemovedListState();
}

class _EventRemovedListState extends State<EventRemovedList> {
  List<EventRemoval>? _people;
  bool _failed = false;
  bool _undoing = false;
  String? _undoError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final people = await AppScope.api(context).eventRemovals(widget.eventId);
      if (mounted) setState(() => _people = people);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _undo(UserSummary user) async {
    final t = GrouplessEventsMessages.of(context);
    setState(() {
      _undoing = true;
      _undoError = null;
    });
    try {
      await AppScope.api(
        context,
      ).setEventRemoval(widget.eventId, user.id, removed: false);
      if (!mounted) return;
      setState(() => _undoing = false);
      widget.onChanged();
      await _load();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _undoing = false;
        _undoError = e.message.isNotEmpty ? e.message : t.failed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = GrouplessEventsMessages.of(context);
    final scheme = Theme.of(context).colorScheme;
    if (_failed) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Text(t.failed, style: TextStyle(color: scheme.error)),
        ),
      );
    }
    final people = _people;
    if (people == null) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (people.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Center(child: Text(t.noneRemoved)),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final p in people)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: UserAvatar(avatar: p.user.avatar, name: p.user.name),
            title: Text(p.user.displayName),
            onTap: () => context.push('/profil/${p.user.id}'),
            trailing: OutlinedButton(
              onPressed: _undoing ? null : () => _undo(p.user),
              child: Semantics(
                label: t.undoNamed(p.user.name ?? ''),
                excludeSemantics: true,
                child: Text(t.undo),
              ),
            ),
          ),
        if (_undoError != null)
          Text(_undoError!, style: TextStyle(color: scheme.error)),
      ],
    );
  }
}
