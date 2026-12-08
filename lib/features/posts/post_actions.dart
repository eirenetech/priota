import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/modules/modules.dart';
import 'package:priota/app/links.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/api/theta_api.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/config.dart';
import 'package:priota/features/posts/models.dart';
import 'package:priota/features/posts/posts_api.dart';
import 'package:priota/features/posts/widgets/moderation_dialogs.dart';
import 'package:priota/l10n/theta/c_post.dart';
import 'package:priota/l10n/theta/c_share.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/l10n/theta/group_documents.dart';
import 'package:priota/l10n/theta/lib.dart';
import 'package:priota/ui/dialogs.dart';
import 'package:priota/features/posts/text_utils.dart';

/// Callers get [PostCardX] (`wasRemoved`, `isHidden`, …) with this import.
export 'package:priota/features/posts/models.dart' show PostCardX;

enum _Action {
  goToPost,
  messageParticipants,
  edit,
  addToDocuments,
  hide,
  unhide,
  pin,
  unpin,
  shareInChat,
  makePublic,
  makePrivate,
  mute,
  unmute,
  copyLink,
  copyText,
  sendAsMessage,
  shareToGroup,
  delete,
  report,
}

/// Ready files of a post that are not in the group's documents yet.
List<PostAttachment> filableFiles(List<PostAttachment> all) => [
  for (final a in all)
    if (a.kind == 'file' && a.isReady && !a.inDocuments) a,
];

/// The post's "…" menu (Theta's `PostActionMenu`): every action
/// `post.can` allows, then the request, confirmations and errors.
///
/// Returns the changed post, or null when nothing changed. A deleted post
/// comes back with [PostCardX.wasRemoved] set; a hidden one with `isHidden`.
/// [group] (the full group, when the caller has it) enables "Del i en
/// gruppe" for a public post. [onPostPage] leaves out "Gå til opslaget".
Future<PostCard?> showPostActions(
  BuildContext context,
  PostCard post, {
  Group? group,
  bool onPostPage = false,
}) async {
  final m = CPostMessages.of(context);
  final common = CommonMessages.of(context);
  final me = AppScope.read(context).me;
  final can = post.can;
  final filable = filableFiles(post.allAttachments);
  final reportDone = reportedAll(
    context,
    post.id,
    canFlag: can['flag'] == true,
    canReportIllegal: can['reportIllegal'] == true,
  );
  final permalink = post.permalink ?? post.path;
  final postIsPublic = post.isPublic || group?.privacyLevel == 'public_group';

  final actions = <SheetAction<Object>>[
    if (!onPostPage)
      SheetAction(
        value: _Action.goToPost,
        label: m.goToPost,
        icon: Icons.open_in_new,
      ),
    if (can['react'] == true &&
        !permalink.startsWith('/begivenheder/') &&
        ((!post.isAnonymous &&
                post.author != null &&
                post.author!.id != me?.id) ||
            post.replyCount > 0))
      SheetAction(
        value: _Action.messageParticipants,
        label: m.messageParticipants,
        icon: Icons.forum_outlined,
      ),
    if (can['edit'] == true)
      SheetAction(value: _Action.edit, label: common.edit, icon: Icons.edit),
    if (can['addToDocuments'] == true && filable.isNotEmpty)
      SheetAction(
        value: _Action.addToDocuments,
        label: GroupDocumentsMessages.of(context).addToDocumentsAction,
        icon: Icons.drive_folder_upload_outlined,
      ),
    if (can['hide'] == true)
      SheetAction(
        value: _Action.hide,
        label: common.hide_,
        icon: Icons.visibility_off_outlined,
      ),
    if (can['unhide'] == true)
      SheetAction(
        value: _Action.unhide,
        label: m.showAgain,
        icon: Icons.visibility_outlined,
      ),
    if (can['pin'] == true)
      SheetAction(value: _Action.pin, label: m.pin, icon: Icons.push_pin),
    if (can['unpin'] == true)
      SheetAction(
        value: _Action.unpin,
        label: m.unpin,
        icon: Icons.push_pin_outlined,
      ),
    if (can['shareInChat'] == true)
      SheetAction(
        value: _Action.shareInChat,
        label: m.shareInChat,
        icon: Icons.chat_outlined,
      ),
    if (can['makePublic'] == true)
      SheetAction(
        value: _Action.makePublic,
        label: m.makePublic,
        icon: Icons.public,
      ),
    if (can['makePrivate'] == true)
      SheetAction(
        value: _Action.makePrivate,
        label: m.makePrivate,
        icon: Icons.lock_outline,
      ),
    if (me != null && !post.isPending)
      post.notificationsMuted
          ? SheetAction(
              value: _Action.unmute,
              label: m.unmuteNotifications,
              icon: Icons.notifications_active_outlined,
            )
          : SheetAction(
              value: _Action.mute,
              label: m.muteNotifications,
              icon: Icons.notifications_off_outlined,
            ),
    if (me != null && !permalink.startsWith('/begivenheder/'))
      SheetAction(
        value: _Action.sendAsMessage,
        label: m.sendAsMessage,
        icon: Icons.send_outlined,
      ),
    SheetAction(value: _Action.copyLink, label: m.copyLink, icon: Icons.link),
    if (_plainText(post).isNotEmpty)
      SheetAction(value: _Action.copyText, label: m.copyText, icon: Icons.copy),
    if (me != null && postIsPublic && !permalink.startsWith('/begivenheder/'))
      SheetAction(
        value: _Action.shareToGroup,
        label: m.shareToGroup,
        icon: Icons.group_add_outlined,
      ),
    if (can['delete'] == true)
      SheetAction(
        value: _Action.delete,
        label: common.delete,
        icon: Icons.delete_outline,
        destructive: true,
      ),
    if ((can['flag'] == true || can['reportIllegal'] == true) && !reportDone)
      SheetAction(
        value: _Action.report,
        label: m.report,
        icon: Icons.flag_outlined,
      ),
  ];

  // Entries from the enabled modules (read-aloud: "Læs op").
  for (final a in ModuleScope.postActionsOf(context, post)) {
    actions.add(SheetAction<Object>(value: a, label: a.label, icon: a.icon));
  }
  final choice = await showActionSheet<Object>(
    context,
    title: m.postActions(_spokenAuthor(context, post)),
    actions: actions,
  );
  if (choice == null || !context.mounted) return null;
  if (choice is ModuleAction) {
    await choice.onSelected(context);
    return null;
  }
  return _run(
    context,
    post,
    choice as _Action,
    filable: filable,
    permalink: permalink,
  );
}

String _spokenAuthor(BuildContext context, PostCard post) {
  final m = CPostMessages.of(context);
  final me = AppScope.read(context).me;
  if (post.isAnonymous) {
    return post.author != null && post.author!.id == me?.id
        ? m.youAnonymous
        : m.anonymous;
  }
  final app = post.viaApp;
  if (app != null && app.postedAsApp) return app.name;
  return post.author?.name ?? m.anonymous;
}

String _plainText(PostCard post) {
  final html = post.bodyHtml;
  if (html != null && html.isNotEmpty) return htmlToPlainText(html);
  return post.excerpt;
}

Future<PostCard?> _run(
  BuildContext context,
  PostCard post,
  _Action action, {
  required List<PostAttachment> filable,
  required String permalink,
}) async {
  final api = AppScope.api(context);
  final m = CPostMessages.of(context);
  final lib = LibMessages.of(context);
  final groupRef = '${post.group.id}';

  /// Runs [call]; on an error shows [failed] (or the server's text).
  Future<PostCard?> attempt(
    Future<PostCard?> Function() call,
    String failed,
  ) async {
    try {
      return await call();
    } on ApiException catch (e) {
      if (context.mounted) {
        showToast(context, e.message.isNotEmpty ? e.message : failed);
      }
      return null;
    }
  }

  switch (action) {
    case _Action.goToPost:
      context.push(permalink);
      return null;
    case _Action.messageParticipants:
      await openHref(context, '/beskeder/ny?opslag=${post.id}');
      return null;
    case _Action.edit:
      final updated = await context.push<PostCard>(
        '/grupper/${post.group.slug}/opslag/${post.id}/rediger',
      );
      return updated;
    case _Action.addToDocuments:
      await showAddToDocumentsDialog(
        context,
        groupRef: groupRef,
        groupSlug: post.group.slug,
        files: filable,
      );
      return null;
    case _Action.hide:
      Json? hidden;
      final ok = await showRemoveContentDialog(
        context,
        kind: ContentKind.post,
        delete: false,
        moderating: post.can['removalNotifiesAuthor'] == true,
        groupRef: groupRef,
        remove: (ruleId) async =>
            hidden = await api.hidePost(post.id, ruleId: ruleId),
      );
      if (!ok) return null;
      return hidden != null && hidden!.isNotEmpty
          ? PostCard.fromJson(hidden!)
          : post.copyWithRaw({'isHidden': true});
    case _Action.unhide:
      return attempt(() async {
        final r = await api.unhidePost(post.id);
        return r.isEmpty
            ? post.copyWithRaw({'isHidden': false})
            : PostCard.fromJson(r);
      }, lib.unhideFailed('post'));
    case _Action.pin:
      return attempt(() => api.pinPost(post.id), m.pinFailed);
    case _Action.unpin:
      return attempt(() => api.unpinPost(post.id), m.unpinFailed);
    case _Action.shareInChat:
      try {
        final r = await api.shareInChat(post.id);
        if (context.mounted) showToast(context, m.sharedInChat);
        return r;
      } on ApiException catch (e) {
        if (!context.mounted) return null;
        if (e.status == 409 || e.status == 403) {
          showToast(
            context,
            e.message.isNotEmpty ? e.message : m.alreadyInChat,
          );
          return post.copyWithRaw({
            'can': {...post.can, 'shareInChat': false},
          });
        }
        showToast(context, m.shareInChatFailed);
        return null;
      }
    case _Action.makePublic:
      final ok = await showConfirmDialog(
        context,
        title: m.confirmPublicTitle,
        body: m.confirmPublicBody,
        confirmLabel: m.makePublic,
      );
      if (!ok || !context.mounted) return null;
      return attempt(() => api.makePostPublic(post.id), m.makePublicFailed);
    case _Action.makePrivate:
      return attempt(() => api.makePostPrivate(post.id), m.makePrivateFailed);
    case _Action.mute:
      return attempt(() async {
        await api.mutePost(post.id);
        return post.copyWithRaw({'notificationsMuted': true});
      }, m.notificationsFailed);
    case _Action.unmute:
      return attempt(() async {
        await api.unmutePost(post.id);
        return post.copyWithRaw({'notificationsMuted': false});
      }, m.notificationsFailed);
    case _Action.sendAsMessage:
      // The messages area's "Send opslag som besked" (`/beskeder/send`).
      await context.push(
        '/beskeder/send?del=${Uri.encodeQueryComponent('/opslag/${post.id}')}',
      );
      return null;
    case _Action.copyLink:
      final link = permalink.startsWith('/begivenheder/')
          ? permalink
          : '/opslag/${post.id}';
      await Clipboard.setData(ClipboardData(text: resolveUrl(link)!));
      if (context.mounted) {
        showToast(context, CShareMessages.of(context).linkCopied);
      }
      return null;
    case _Action.copyText:
      await Clipboard.setData(ClipboardData(text: _plainText(post)));
      if (context.mounted) {
        showToast(context, CommonMessages.of(context).copied);
      }
      return null;
    case _Action.shareToGroup:
      await _shareToGroup(context, post);
      return null;
    case _Action.delete:
      final ok = await showRemoveContentDialog(
        context,
        kind: ContentKind.post,
        delete: true,
        moderating: post.can['removalNotifiesAuthor'] == true,
        groupRef: groupRef,
        remove: (ruleId) => api.deletePost(post.id, ruleId: ruleId),
      );
      return ok ? post.markedRemoved() : null;
    case _Action.report:
      await showContentReportDialog(
        context,
        id: post.id,
        kind: ContentKind.post,
        canFlag: post.can['flag'] == true,
        canReportIllegal: post.can['reportIllegal'] == true,
        groupRef: groupRef,
      );
      return null;
  }
}

/// "Del i en gruppe": the viewer's groups they may post in (not this one);
/// picking one opens its composer with the link filled in.
Future<void> _shareToGroup(BuildContext context, PostCard post) async {
  final m = CPostMessages.of(context);
  final api = AppScope.api(context);
  final router = GoRouter.of(context);
  final groups = <Group>[];
  try {
    String? cursor;
    for (var i = 0; i < 5; i++) {
      final page = await api.groups(cursor: cursor);
      groups.addAll(page.items);
      if (!page.hasMore || page.nextCursor == null) break;
      cursor = page.nextCursor;
    }
  } on ApiException catch (e) {
    if (context.mounted) showError(context, e);
    return;
  }
  if (!context.mounted) return;
  final eligible = [
    for (final g in groups)
      if (g.can['createPost'] == true && g.slug != post.group.slug) g,
  ];
  if (eligible.isEmpty) {
    showToast(context, m.noGroupToShareIn);
    return;
  }
  final picked = await showActionSheet<Group>(
    context,
    title: m.shareToGroup,
    actions: [
      for (final g in eligible)
        SheetAction(value: g, label: g.name, icon: Icons.groups_outlined),
    ],
  );
  if (picked == null) return;
  router.push(
    Uri(
      path: '/grupper/${picked.slug}/skriv',
      queryParameters: {'del': '/opslag/${post.id}'},
    ).toString(),
  );
}
