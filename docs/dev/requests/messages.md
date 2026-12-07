# Requests from the messages area

Changes this area would like in files it does not own. Each is worked around
inside `lib/features/messages/` for now.

## lib/core/api/upload.dart

1. **Send uploads through the `ApiClient`'s HTTP client** (`req.send()` uses
   a fresh client), so tests can mock `POST /uploads` and a 401 there ends
   the session like any other call.
2. **Video uploads on a TUS host** (`POST /uploads/video` + tus). Today a
   picked video goes to `POST /uploads` and may be refused; the composer
   shows the server's message.

## lib/core/api/models.dart

Fields this area reads from `raw` (extensions in
`lib/features/messages/models.dart`), which belong on the core models:

- `Conversation`: `participants` with `isSelf` (today only `others`),
  `participantCount`, `formerParticipants`, `deletedParticipantCount`,
  `addedBy`, `createdBy`, `sharedGroups` (`TenuredGroup`), `senderContext`,
  `muted`, `mutedUntil`, `postCardPush`, `lastReadMessageId`, `activeCall`,
  `lastMessage.actionCode`.
- `Message`: `actionCode`, `call`, `sharedBy`, `publishedAt` (null while a
  video holds it back), `replyToMessageId`, `bodyHtml`,
  `replyTo.author`/`attachmentKind`.
- Inline Danish in core: `UserSummary.displayName` ('Slettet bruger'),
  `Conversation.title` ('Noter til mig selv', 'Samtale'),
  `Message.authorName` ('Ukendt'). This area uses `conversationTitle` /
  `personName` from `participants.dart` (Theta's rules and texts) instead.

## lib/core/api/theta_api.dart

- The v1 conversation calls (`conversations`, `messages`, `sendMessage`,
  `markConversationRead`, `acceptConversation`, `declineConversation`) are
  no longer used; `sendMessage` also lacks the required `Idempotency-Key`.
  Remove them, or point other areas at `MessagesApi`
  (`lib/features/messages/messages_api.dart`).

## lib/core/util/format.dart

- `relativeTime` is Danish-only. This area has `timeAgo`/`sentTime`
  (`widgets/time_text.dart`) on `CTimeMessages` + the locale's `intlTag`;
  a shared version would serve feed, comments and notifications too.

## lib/ui/

- **Emoji picker**: `ReactionBar` offers six quick emoji; Theta has search,
  recents, the group's own emoji and the full catalogue.
- **QR code** widget (a package, e.g. `qr_flutter`) for the conversation
  invite link ("Hent QR-kode").
- **Share** (system share sheet) for the invite link.
- Inline texts in shared widgets: `DesktopRefreshButton` ('Opdatér'),
  `PagedListView` ('Prøv igen', 'Her er ingenting endnu.'),
  `AttachmentsView` ('Behandles…'), `ProfileButton` ('Profil', 'Log ud').

## Other areas (links into this one)

- Posts: "Send som besked" → `/beskeder/send?del=/opslag/{id}` (add
  `&blandt={slug}` for a members-only post); "Skriv til deltagerne" →
  `/beskeder/ny?opslag={id}`; "Del i gruppechatten" is
  `POST /posts/{id}/share-in-chat` (posts area).
- Groups: "Send gruppe som besked" → `/beskeder/send?del=/grupper/{slug}`;
  the group's **Chat** tab (when `GET /groups/{ref}/chat` has a
  `conversationId`) → `/beskeder/{conversationId}` (or `/gruppe-kanal/{slug}`);
  "Skriv til medlemmerne" → `/beskeder/ny?gruppe={slug}`.
- Profile: "Skriv besked" → `/beskeder/ny?til-id={userId}`.
- Group admin: Gruppechat on/off/delete (`/grupper/[slug]/admin/gruppechat`).
- Invitations: `/invitationer/samtale/[token]` (a conversation's invite
  link landing page).

## lib/app/

- The shell's tab badge for Beskeder should keep using
  `me.badges.unreadConversationCount`; this area calls `auth.refreshMe()`
  after reads, so it updates.
- A desktop header dropdown of recent conversations (`MessagesDropdown`) and
  the docked pop-up chats (`ChatDock`) are shell-level; not ported.
