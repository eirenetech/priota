import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/events/event_format.dart';
import 'package:priota/features/events/events_api.dart';
import 'package:priota/features/posts/post_screen.dart';
import 'package:priota/l10n/theta/events.dart';
import 'package:priota/l10n/theta/groups.dart';
import 'package:priota/ui/states.dart';

/// `/begivenheder/[id]/opslag/[postId]`: one post of an event's discussion.
/// The post is read through the event (`GET /events/{id}/posts/{postId}`),
/// which answers 404 for a post that is not this event's, and then shown
/// with the app's own post page.
class EventPostScreen extends StatefulWidget {
  const EventPostScreen({
    super.key,
    required this.eventId,
    required this.postId,
    this.initial,
  });

  final int eventId;
  final int postId;
  final PostCard? initial;

  @override
  State<EventPostScreen> createState() => _EventPostScreenState();
}

class _EventPostScreenState extends State<EventPostScreen> {
  PostCard? _post;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _post = widget.initial;
    if (_post == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    }
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final p = await AppScope.api(context)
          .eventPost(widget.eventId, widget.postId);
      if (mounted) setState(() => _post = p);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final post = _post;
    if (post != null) {
      return PostScreen(postId: widget.postId, initial: post);
    }
    final tg = GroupsMessages.of(context);
    final te = EventsMessages.of(context);
    final error = _error;
    final notFound =
        widget.eventId <= 0 ||
        widget.postId <= 0 ||
        (error is ApiException && error.code == 'notFound');
    return Scaffold(
      appBar: AppBar(title: Text(tg.backToDiscussion)),
      body: notFound
          ? EmptyView(
              text: tg.postNotFound,
              action: TextButton(
                onPressed: () => context.push(eventPath(widget.eventId)),
                child: Text(te.backToEvent),
              ),
            )
          : error != null
          ? ErrorView(error: error, onRetry: _load)
          : const LoadingView(),
    );
  }
}
