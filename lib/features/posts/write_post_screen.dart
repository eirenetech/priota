import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/app/nav.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/api/theta_api.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/util/desktop.dart';
import 'package:priota/features/posts/composer/post_composer.dart';
import 'package:priota/l10n/theta/c_composer.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/groups.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/ui/states.dart';
import 'package:priota/theme/skin_widgets.dart';

/// `/grupper/:slug/skriv`: write a post in a group (Theta's write page).
/// `?del=/opslag/123` starts the text with that post's link ("Del i en
/// gruppe").
class WritePostScreen extends StatefulWidget {
  const WritePostScreen({super.key, required this.slug, this.sharePath});

  final String slug;
  final String? sharePath;

  @override
  State<WritePostScreen> createState() => _WritePostScreenState();
}

class _WritePostScreenState extends State<WritePostScreen> {
  final _composerKey = GlobalKey<PostComposerState>();
  final _asyncKey = GlobalKey<AsyncViewState<Group>>();
  bool _posted = false;

  Future<bool> _confirmLeave() async {
    final c = _composerKey.currentState;
    if (_posted || c == null || !c.isDirty) return true;
    final m = CComposerMessages.of(context);
    final ok = await showConfirmDialog(
      context,
      title: m.discardPostTitle,
      body: c.hasPoll ? m.discardPostWithPollBody : m.discardPostBody,
      confirmLabel: m.discard,
      destructive: true,
    );
    if (ok) await c.discardDraft();
    return ok;
  }

  void _close() async {
    if (!await _confirmLeave() || !mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/grupper/${widget.slug}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = GroupsMessages.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(g.writePostTitle),
          leading: IconButton(
            tooltip: CommonMessages.of(context).close,
            icon: const Icon(Icons.close),
            onPressed: _close,
          ),
        ),
        body: AsyncView<Group>(
          key: _asyncKey,
          load: () => AppScope.api(context).group(widget.slug),
          builder: (context, group) {
            if (group.can['createPost'] != true) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(g.onlyMembersCanPost),
                    TextButton(
                      onPressed: () => openGroup(context, widget.slug),
                      child: Text(g.backToGroup),
                    ),
                  ],
                ),
              );
            }
            return SingleChildScrollView(
              padding: readablePadding(
                MediaQuery.sizeOf(context).width,
                vertical: 16,
              ).add(const EdgeInsets.symmetric(horizontal: 16)),
              // The studio skins put the composer on a panel.
              child: SkinPanel(
                padding: context.skin.isClassic
                    ? EdgeInsets.zero
                    : const EdgeInsets.all(18),
                child: PostComposer(
                  key: _composerKey,
                  groupId: group.id,
                  groupSlug: widget.slug,
                  allowAnonymous: group.raw['allowAnonymousPosts'] == true,
                  canMentionEveryone: group.can['moderate'] == true,
                  prefillPath: widget.sharePath,
                  onPosted: (post) {
                    _posted = true;
                    context.pushReplacement(
                      '/grupper/${widget.slug}/opslag/${post.id}',
                      extra: post,
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
