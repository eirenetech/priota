# Requests from the posts area (shared, read-only files)

Each is worked around inside `lib/features/posts/`; the shared change would
let the workaround go.

1. **`lib/core/api/models.dart` `Attachment`: add `raw`** (or `uploadId`,
   `hlsUrl`, `waveform`, `durationSeconds`, `unplayable`, `contentType`,
   `filesize`, `inDocuments`). Workaround: `PostAttachment` in
   `features/posts/models.dart` parses `post.raw['attachments']`.
2. **`PostCard`: `bodyHtml`, `bodyMarkdown`, `isPublic`, `isHidden`,
   `notificationsMuted`, `publishedAt` (nullable, distinct from
   `createdAt`), `topLevelCommentCount`, `appCard`, `viaApp`, `broadcast`,
   full `polls` (`Poll` lacks `id`, `type`, `status`, `myVotes`, `can`,
   option `digest`)**. Workaround: extension `PostCardX` reads `raw`.
   Also: `PostCard.createdAt` prefers `publishedAt`; `markRead` wants the
   server's own time, which is fine either way.
3. **`PostCard.authorName` / `Comment.authorName` / `UserSummary.displayName`
   / `Group.privacyLabel` / `Conversation.title` return inline Danish**
   ('Anonym', 'Ukendt', 'Slettet bruger', …). The posts area does not use
   them (it uses `cPost.anonymous` etc.); they should move to message modules.
4. **`lib/ui/post_card.dart`, `lib/ui/post_parts.dart`,
   `lib/core/util/format.dart` (`relativeTime`, `plural`) and
   `DesktopRefreshButton` (`'Opdatér'`) have inline Danish.** The post page
   no longer uses `PostCardView`/`ReactionBar`/`AttachmentsView`/`PollsView`;
   the feed and group pages still do. Suggest they switch to `PostView`-like
   pieces from this area, or the shared widgets take messages.
5. **`uploadBytes` (`lib/core/api/upload.dart`)**: uses `req.send()` (a new
   `http.Client`, not the `ApiClient`'s), so it cannot be mocked except with
   `http.runWithClient`, and reports progress only as 0 and 1. Suggest
   sending through the `ApiClient`'s client and streaming the body for real
   progress (the tray already shows `uploadingPercent`).
6. **Audio in private groups**: `audioplayers`' `UrlSource` sends no
   `Authorization` header. If Theta's upload URLs need the session for
   private groups, a shared helper that downloads to a temp file (with
   `imageHeaders`) would fix audio; video already passes headers.
7. **Router**: `/beskeder/ny?opslag={id}` (write to a post's participants)
   is opened with `openHref`; the messages area should own that route
   (`postParticipants()` in `posts_api.dart` gives the people and an
   existing `conversationId`).
8. **Feed/group cards** should call `showPostActions(context, post, group:)`
   for their "…" and handle `wasRemoved` / `isHidden` on the result.
