# Status: posts (posts, comments, the composer)

Tested against mocks only (`MockClient` with spec-shaped JSON); nothing here
has been run against a real Theta server.

## Pages

| Web path | Status | Notes |
|---|---|---|
| `/opslag/[id]` | ✅ | Shows the post in place (upstream redirects to the group path; same screen here). `7e2`-style ids are "findes ikke", as upstream's `parsePostId`. |
| `/grupper/[slug]/opslag/[id]` | 🟡 | Everything below works. Missing: 1 Hz live polling (`?ifChanged=`; there is refresh/pull-to-refresh instead), the group sidebar (`GroupInfoSidebar`, groups area), channel-mode redirect (`/gruppe-kanal`), the moderation "back to queue" chip. |
| `/grupper/[slug]/skriv` | ✅ | `group.can.createPost` gate, `?del=/opslag/123` prefill, draft per group, discard confirm. Not ported: `?ramme=1` (Theta's native-app frame), the verification wall (the server's `verificationRequired` error is shown instead). |
| `/grupper/[slug]/opslag/[id]/rediger` | ✅ | Text and attachments (`PATCH /posts/{id}`), mentions shown by name, `heldAfterEdit` notice. As upstream: no title/poll/anonymous editing. |

## Post functions

| Function | Status | Notes |
|---|---|---|
| Header: author / anonymous / "(name)" for moderators / app byline, group, time, edited, hidden chip, public badge, pinned, broadcast chip | ✅ | Bot badge, affiliation and verification badges not drawn. |
| Body (`bodyBlocks` via shared `BodyBlocksView`), title rule (`showPostTitle`) | ✅ | |
| Edit, delete (moderator may cite a rule), hide, unhide, pin, unpin, make public (confirm) / private, mute/unmute notifications, share in group chat, copy link, copy text | ✅ | `showPostActions` |
| Flag to moderators (`POST /posts/{id}/flags`, rule picker), report illegal content (`POST /posts/{id}/reports`, categories, receipt), "Anmeldt ✓" per session | ✅ | Dialog on every width (upstream uses the `/anmeld` page on phones). |
| Add attachment to documents (folder picker, 409 = already there) | ✅ | |
| Who reacted (`GET /posts/{id}/reactions`, tab per emoji, paged; add/remove own) | ✅ | Tap a chip = who reacted, double tap = toggle (as upstream). |
| Reactions: toggle, optimistic, quick six + group custom emoji (`GET /groups/{ref}/emojis`) + a small standard set, anonymous-author confirm | 🟡 | No full Unicode catalogue (no emoji data in Priota) and no `GET /me/emoji-frequencies` ordering. |
| Participants: "Skriv til deltagerne" → `/beskeder/ny?opslag={id}` | 🟡 | Opens via `openHref` (messages area owns that page; until it exists it opens the web). `postParticipants()` is in `posts_api.dart` for it. |
| Share to a group (`/grupper/{slug}/skriv?del=…`) | ✅ | Offered for public posts when the caller passes the `Group`. |
| Send as message (`SendPostDialog`) | ⏭️ | Needs the messages area's recipient picker / conversation lookup. |
| Mark read (`POST /posts/read` with the newest server time on screen) + `POST /notifications/read {postId}` | ✅ | |
| Polls: single/multiple, min/max, change answer, remove vote, withheld results lines, closes-on, voter faces | ✅ | |
| App cards: fields, badge, body, link, actions with confirm, result message | ✅ | |
| Link previews (`GET /link-previews`, first non-mention link, `dismissedLinkPreviewUrl` honoured) | ✅ | Kinds drawn as one generic card. |
| Images: grid + lightbox (arrows, keys, Escape, counter, alt text) | ✅ | No GIF pause, no comment side panel in the lightbox. |
| Video: in-app player on Linux (GStreamer), macOS, mobile and web; processing/failed states; remove failed video / delete post | ✅ | Tries MP4 first, then HLS if available. On Linux a missing GStreamer plugin shows what is missing, the install command for the distribution (`/etc/os-release`: Debian/Ubuntu, Fedora, Arch) and "Prøv igen", which rescans GStreamer's registry. |
| Audio (`audioplayers`): play/pause, seek, speed 1/1.5/2/0.5 | ✅ | No waveform. May need auth for private uploads (see requests). |
| Pending post (`publishedAt == null`) status line | ✅ | |
| `commentsLocked` (non-member on a public post) → join prompt | 🟡 | Shows the text and a link to the group; joining itself is the groups area's. |

## Comments

| Function | Status | Notes |
|---|---|---|
| Thread: top level paged with `?depth=1` (oldest first, "Vis N kommentarer mere"), replies per branch on demand (`GET /posts/{commentId}/comments`, whole subtree), one level of indent like the web | ✅ | Upstream reads the whole thread (`depth=all`) and reveals in batches of 3; the gap logic is simplified. |
| Reply (any depth, opens with `@author`), edit (inline, `GET` then `PATCH`), delete (tombstone when it has replies), hide, unhide, react, who reacted, flag, report, add to documents | ✅ | |
| Removed / hidden / pending / failed-video states | ✅ | |
| Highlight from `#kommentar-9,7` | 🟡 | Tints loaded comments; does not open a branch or scroll to it. |
| Anonymous comments where allowed, own anonymous post defaults on, name confirm, `anonymousNotAllowed` handling | ✅ | |
| New-comment announcer, unread markers, live updates | ⏭️ | No polling yet. |

## Composer (`lib/features/posts/composer/`)

| Function | Status | Notes |
|---|---|---|
| Markdown text; mentions from `GET /users?inGroup=` (local filter when one page, else debounced search), sent as `@[id]`; `@alle` for moderators | ✅ | |
| Emoji: picker button; `:code` suggests the group's custom emoji | 🟡 | No standard-emoji shortcode catalogue. |
| Formatting row and Ctrl/Cmd+B/I/U, link dialog | ✅ | Markdown in a plain field (no rich preview). |
| Attachments: `file_picker`, size limits from `GET /meta`, `POST /uploads` with `GroupUploadScope`, videos via `POST /uploads/video` + TUS (create/PATCH/HEAD resume/DELETE abort, retries) when `uploads.videoTus`, reorder, remove, alt text | ✅ | No paste or drag-and-drop of files. Multipart upload progress is 0/1 only (core `uploadBytes`). |
| Poll creation (2–20 options, multiple, anonymous, results visibility, close time, validation) | ✅ | |
| Anonymous toggle when `group.allowAnonymousPosts` | ✅ | |
| Drafts in `shared_preferences` (`theta:draft:post:{slug}`, `theta:draft:comment:{postId}[:{parentId}]`), with mentions; wiped for another user | ✅ | |
| Ctrl/Cmd+Enter; Enter sends in comment boxes on desktop (Shift+Enter = line break) | ✅ | |
| `Idempotency-Key` per action, reused on retry of the same content | ✅ | |

## For other areas

- `showPostActions(context, post, {group, onPostPage})` in
  `lib/features/posts/post_actions.dart`: the "…" menu. Returns the changed
  post, `null` when nothing changed; a deleted post comes back with
  `wasRemoved` (extension `PostCardX`, exported from that file), a hidden one
  with `isHidden`.
- `PostComposer` (`composer/post_composer.dart`): the whole post form for a
  group; `onPosted(PostCard)`.
- `CommentComposer` (`composer/comment_composer.dart`): a comment or reply box.
- `ComposerField` + `ComposerController` (`composer/`): the text field with
  mentions/emoji, reusable for messages (`rawMarkdown` gives `@[id]`).
- `AttachmentsController` + `AttachmentTray`: uploads with any `UploadScope`
  (TUS video included).
- Widgets: `PostView`, `PollView`, `AppCardView`, `ReactionChips`,
  `showEmojiPicker`, `showWhoReacted`, `MediaGrid`, `openLightbox`,
  `LinkPreviewCard`, `showContentReportDialog`, `showRemoveContentDialog`.
