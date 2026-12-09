// A small made-up Theta for the preview screenshots: the prototype's
// people, groups, posts, events and conversations, shaped as
// .upstream/theta/backend/openapi.json answers. Made-up names only.

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

final _now = DateTime.now().toUtc();
String _ago(Duration d) => _now.subtract(d).toIso8601String();

const _avatar = {'small': '', 'medium': '', 'large': ''};
Map<String, Object?> person(int id, String name) => {
  'id': id,
  'name': name,
  'avatar': _avatar,
  'isBot': false,
};

final me = {
  ...person(1, 'Sofie Holm'),
  'firstName': 'Sofie',
  'lastName': 'Holm',
  'email': 'sofie@example.org',
  'hasPassword': true,
  'badges': {
    'unreadNotificationCount': 2,
    'unreadConversationCount': 2,
    'unreadMessageCount': 3,
    'hasUnseenDmActivity': false,
  },
  'can': {'createGroup': true, 'administerSite': false, 'invite': true},
  'locale': 'da',
  'theme': 'system',
  'textSize': 'normal',
  'boldText': false,
  'highContrast': false,
  'dmSharedGroupsOnly': false,
  'experiments': <String>[],
  'enabledExperiments': <String>[],
  'welcome': false,
  'verification': {
    'isVerified': true,
    'method': 'mitid',
    'requiredFrom': null,
    'enforced': false,
  },
};

final maja = person(2, 'Maja Lind');
final jonas = person(3, 'Jonas Birk');
final amina = person(4, 'Amina Saïd');

Map<String, Object?> groupSummary(int id, String slug, String name) => {
  'id': id,
  'slug': slug,
  'name': name,
};

Map<String, Object?> group(
  int id,
  String slug,
  String name,
  int members,
  String description, {
  int unread = 0,
}) => {
  ...groupSummary(id, slug, name),
  'description': description,
  'descriptionHtml': '<p>$description</p>',
  'descriptionBlocks': [
    {
      'type': 'paragraph',
      'content': [
        {'type': 'text', 'text': description},
      ],
    },
  ],
  'sidebarCards': <Object>[],
  'privacyLevel': 'public_group',
  'welcomeGreeting': null,
  'requiresApproval': false,
  'applicationQuestions': <String>[],
  'memberCount': members,
  'memberCountBasis': 'live',
  'coverImageUrl': null,
  'coverThumbUrl': null,
  'coverSquareUrl': null,
  'baseLocation': 'Aarhus',
  'point': null,
  'parentGroup': null,
  'ancestors': <Object>[],
  'depth': 0,
  'audience': null,
  'subGroupCount': 0,
  'moderationMode': 'flag_mode',
  'allowAnonymousPosts': false,
  'allowPublicPosts': true,
  'sharePostsInChat': false,
  'shareEventsInChat': false,
  'customEmojisEnabled': false,
  'customEmojisWhoCanAdd': 'members',
  'documentsWhoCanUpload': 'members',
  'whoCanInvite': 'members',
  'documentCount': 2,
  'customEmojiCount': 0,
  'isFavourite': true,
  'isFollowing': false,
  'unreadCount': unread,
  'hiddenTabs': null,
  'viewerMembership': {
    'status': 'active',
    'role': 'member',
    'isFavourite': true,
    'showWelcome': false,
    'suspendedUntil': null,
    'suspensionReason': null,
  },
  'can': {
    'readContent': true,
    'createPost': true,
    'comment': true,
    'react': true,
    'join': false,
    'leave': true,
    'withdraw': false,
    'uploadDocument': true,
    'invite': true,
    'moderate': false,
    'administer': false,
    'createSubGroup': false,
    'move': false,
  },
  'pendingCounts': null,
  'joinRequirement': null,
  'createdAt': _ago(const Duration(days: 400)),
};

final groups = [
  group(
    11,
    'friluftsliv-aarhus',
    'Friluftsliv Aarhus',
    312,
    'Ture i skov, ved strand og på stier omkring Aarhus. Alle tempoer er velkomne.',
    unread: 3,
  ),
  group(
    12,
    'byens-vaerksted',
    'Byens værksted',
    148,
    'Vi reparerer radioer, cykler og lamper sammen hver torsdag.',
    unread: 1,
  ),
  group(
    13,
    'faellesspisning',
    'Fællesspisning',
    96,
    'Vi laver mad og spiser sammen i Folkestedet hver anden tirsdag.',
  ),
  group(
    14,
    'bogklubben',
    'Bogklubben',
    64,
    'En roman om måneden og en god snak bagefter.',
  ),
  group(
    15,
    'gronne-garde',
    'Grønne gårde',
    118,
    'Plantekasser, kompost og fælles gårdhaver i Midtbyen.',
  ),
];

Map<String, Object?> post(
  int id,
  Map<String, Object?> g,
  Map<String, Object?> author,
  String title,
  String text,
  Duration age, {
  int replies = 0,
  int likes = 0,
}) => {
  'id': id,
  'group': groupSummary(
    g['id']! as int,
    g['slug']! as String,
    g['name']! as String,
  ),
  'author': author,
  'authorAffiliation': null,
  'isAnonymous': false,
  'anonymousAuthorRef': null,
  'title': title,
  'bodyHtml': '<p>$text</p>',
  'bodyFormat': 1,
  'bodyBlocks': [
    {
      'type': 'paragraph',
      'content': [
        {'type': 'text', 'text': text},
      ],
    },
  ],
  'excerpt': text,
  'dismissedLinkPreviewUrl': null,
  'attachments': <Object>[],
  'polls': <Object>[],
  'createdAt': _ago(age),
  'publishedAt': _ago(age),
  'bumpedAt': _ago(age),
  'editedAt': null,
  'replyCount': replies,
  'reactions': {
    'counts': likes == 0
        ? <Object>[]
        : [
            {'emoji': '❤️', 'count': likes, 'url': null, 'mine': false},
          ],
    'mine': null,
  },
  'comments': <Object>[],
  'isPinned': false,
  'isPublic': true,
  'isBookmarked': false,
  'viewerLastSeenAt': null,
  'unreadCommentCount': 0,
  'topLevelCommentCount': replies,
  'broadcast': null,
  'isHidden': false,
  'can': {
    'comment': true,
    'react': true,
    'edit': false,
    'delete': false,
    'flag': true,
    'reportIllegal': true,
  },
  'permalink': '/grupper/${g['slug']}/opslag/$id',
};

final posts = [
  post(
    101,
    groups[0],
    maja,
    'Søndagstur i Marselisborgskoven',
    'Vi mødes ved skovkanten kl. 10 og går en rolig tur på cirka 6 km. Tag gerne en termokande med. Alle er velkomne!',
    const Duration(hours: 2),
    replies: 2,
    likes: 24,
  ),
  post(
    102,
    groups[1],
    jonas,
    'Radioen er vågnet igen',
    'Den gamle Bang & Olufsen fra 1962 spiller igen efter torsdagens værksted. Tak til alle der hjalp med rørene. Næste gang kigger vi på en pladespiller.',
    const Duration(hours: 5),
    replies: 6,
    likes: 41,
  ),
  post(
    103,
    groups[2],
    amina,
    'Menu til tirsdag',
    'Linsesuppe med citron, hjemmebagt surdejsbrød og æblekage. Skriv gerne hvis du kan tage noget med eller hjælpe med opvasken.',
    const Duration(days: 1),
    replies: 4,
    likes: 17,
  ),
];

/// [days] from today at [hour] local time, so the times read like real ones.
String _at(int days, int hour) {
  final local = DateTime.now();
  return DateTime(
    local.year,
    local.month,
    local.day + days,
    hour,
  ).toUtc().toIso8601String();
}

Map<String, Object?> event(
  int id,
  String title,
  int days,
  int hour,
  String location,
  Map<String, Object?> g, {
  (double, double)? at,
  String? rsvp = 'going',
}) => {
  'id': id,
  'title': title,
  'description': '$title i $location.',
  'location': location,
  'point': at == null ? null : {'lat': at.$1, 'lng': at.$2},
  'startsAt': _at(days, hour),
  'endsAt': _at(days, hour + 3),
  'isPublic': true,
  'groups': [
    groupSummary(g['id']! as int, g['slug']! as String, g['name']! as String),
  ],
  'rsvpSummary': {'goingCount': 14, 'interestedCount': 6, 'notGoingCount': 1},
  'myRsvp': rsvp,
  'goingAvatars': [maja, jonas],
  'commentCount': 3,
  'postCount': 1,
  'can': {'rsvp': true, 'rsvpGoing': true},
};

/// A group Sofie is not in, far from Aarhus: "Nær dig" leaves its event out.
final _farGroup = groupSummary(90, 'musik-kbh', 'Musik i København');

final events = [
  event(
    201,
    'Åbent værksted',
    2,
    17,
    'Byens værksted, Vestergade',
    groups[1],
    at: (56.1567, 10.2049),
  ),
  event(
    205,
    'Koncert på havnen',
    3,
    19,
    'Godsbanen, Aarhus',
    _farGroup,
    at: (56.1527, 10.1965),
    rsvp: null,
  ),
  event(
    204,
    'Vinterkoncert i København',
    4,
    20,
    'Koncerthuset, København',
    _farGroup,
    at: (55.6626, 12.5891),
    rsvp: null,
  ),
  event(
    202,
    'Søndagstur i skoven',
    5,
    10,
    'Marselisborgskoven',
    groups[0],
    at: (56.1295, 10.2134),
  ),
  event(
    203,
    'Fællesspisning',
    7,
    18,
    'Folkestedet',
    groups[2],
    at: (56.1588, 10.2117),
  ),
];

Map<String, Object?> message(
  int id,
  int conv,
  Map<String, Object?> author,
  String text,
  Duration age, {
  bool mine = false,
}) => {
  'id': id,
  'conversationId': conv,
  'kind': 'regular',
  'post': null,
  'actionCode': null,
  'call': null,
  'actionText': null,
  'author': author,
  'sharedBy': null,
  'importedAuthorName': null,
  'bodyHtml': '<p>$text</p>',
  'bodyFormat': 1,
  'bodyBlocks': [
    {
      'type': 'paragraph',
      'content': [
        {'type': 'text', 'text': text},
      ],
    },
  ],
  'bodyMarkdown': text,
  'createdAt': _ago(age),
  'publishedAt': _ago(age),
  'updatedAt': _ago(age),
  'editedAt': null,
  'replyToMessageId': null,
  'replyTo': null,
  'reactions': <Object>[],
  'attachments': <Object>[],
  'isMine': mine,
  'can': {'react': true, 'quote': true, 'delete': mine, 'edit': mine},
};

Map<String, Object?> conversation(
  int id,
  Map<String, Object?> other,
  String last,
  Duration age, {
  int unread = 0,
}) => {
  'id': id,
  'name': null,
  'avatar': _avatar,
  'isGroup': false,
  'isSelfConversation': false,
  'group': null,
  'createdBy': other,
  'addedBy': null,
  'participants': [
    {'user': me, 'isSelf': true},
    {'user': other, 'isSelf': false},
  ],
  'participantCount': 2,
  'formerParticipants': <Object>[],
  'deletedParticipantCount': 0,
  'lastMessageAt': _ago(age),
  'lastMessage': {
    'id': id * 100 + 9,
    'excerpt': last,
    'createdAt': _ago(age),
    'author': other,
    'isMine': false,
    'attachmentKind': null,
    'actionCode': null,
  },
  'sharedGroups': <Object>[],
  'senderContext': null,
  'state': 'accepted',
  'isRequest': false,
  'muted': false,
  'postCardPush': null,
  'unreadCount': unread,
  'hasUnseenActivity': unread > 0,
  'lastReadMessageId': null,
  'activeCall': null,
  'can': {
    'reply': true,
    'rename': false,
    'addParticipants': false,
    'leave': true,
  },
};

final conversations = [
  conversation(
    1,
    maja,
    'Hej Sofie! Har du lyst til at følges til søndagsturen?',
    const Duration(minutes: 12),
    unread: 1,
  ),
  conversation(
    2,
    jonas,
    'Jeg tager en ekstra værktøjskasse med på torsdag.',
    const Duration(hours: 3),
    unread: 1,
  ),
  conversation(
    3,
    amina,
    'Tak for hjælpen til fællesspisningen!',
    const Duration(days: 1),
  ),
];

final thread = [
  message(
    191,
    1,
    maja,
    'Hej Sofie! Kom du med hjem med den rigtige termokande sidst?',
    const Duration(hours: 20),
  ),
  message(
    192,
    1,
    me,
    'Ja! Den bliver pakket sammen med en bunke kanelsnurrer på søndag.',
    const Duration(hours: 19),
    mine: true,
  ),
  message(
    193,
    1,
    maja,
    'Så tager jeg ekstra kopper med.',
    const Duration(hours: 18),
  ),
  message(
    199,
    1,
    maja,
    'Hej Sofie! Har du lyst til at følges til søndagsturen?',
    const Duration(minutes: 12),
  ),
];

Map<String, Object?> notification(
  int id,
  Map<String, Object?> actor,
  String text,
  Duration age, {
  bool read = false,
  int? postId,
}) => {
  'id': id,
  'notificationType': 'replied',
  'isRead': read,
  'createdAt': _ago(age),
  'text': text,
  'href': postId == null ? '/feed' : '/opslag/$postId',
  'template': 'replied',
  'actor': actor,
  'otherActors': <Object>[],
  'uniqueActorCount': 1,
  'groupedIds': [id],
  'notificationCount': 1,
  'unreadCount': read ? 0 : 1,
  'excerpt': null,
  'group': null,
  'groupCoverImageUrl': null,
  'postId': postId,
  'commentId': null,
  'can': {'markRead': true, 'delete': true},
};

final notifications = [
  notification(
    301,
    maja,
    'Maja Lind svarede på dit opslag i Friluftsliv Aarhus',
    const Duration(minutes: 30),
    postId: 101,
  ),
  notification(
    302,
    jonas,
    'Jonas Birk reagerede på dit opslag i Byens værksted',
    const Duration(hours: 4),
    postId: 102,
  ),
  notification(
    303,
    amina,
    'Amina Saïd inviterede dig til Fællesspisning',
    const Duration(days: 2),
    read: true,
  ),
];

const _page = {
  'nextCursor': null,
  'prevCursor': null,
  'hasMore': false,
  'limit': 30,
};

http.Response _json(Object? data, {bool paged = false, int status = 200}) =>
    http.Response.bytes(
      utf8.encode(
        jsonEncode({
          'data': data,
          if (paged) 'page': _page,
          'meta': {'requestId': 'demo'},
        }),
      ),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

/// Answers the reads the main screens make; every other read is an empty
/// page, every write a plain success.
MockClient demoTheta() => MockClient((req) async {
  final path = req.url.path.replaceFirst('/api/v1', '');
  final q = req.url.queryParameters;
  if (req.method != 'GET') return _json(<String, Object?>{});
  if (path == '/me') return _json(me);
  // Sofie's profile: her area is Aarhus (events "Nær dig" measure from it).
  if (path == '/users/1') return _json({...me, 'baseLocation': 'kommune:0751'});
  if (path == '/feed') {
    return _json([
      for (final p in posts) {'sortedAt': p['bumpedAt'], 'post': p},
    ], paged: true);
  }
  if (path == '/groups' || path == '/groups/near') {
    final list = q['member'] == 'me' ? groups.take(3).toList() : groups;
    return _json(list, paged: true);
  }
  for (final g in groups) {
    if (path == '/groups/${g['slug']}' || path == '/groups/${g['id']}') {
      return _json(g);
    }
    if (path == '/groups/${g['slug']}/posts' ||
        path == '/groups/${g['id']}/posts') {
      return _json(
        posts.where((p) => (p['group']! as Map)['slug'] == g['slug']).toList(),
        paged: true,
      );
    }
    if (path.startsWith('/groups/${g['slug']}/')) {
      return _json(<Object>[], paged: true);
    }
  }
  for (final p in posts) {
    if (path == '/posts/${p['id']}') return _json(p);
  }
  if (path == '/events') return _json(events, paged: true);
  for (final e in events) {
    if (path == '/events/${e['id']}') return _json(e);
  }
  if (path == '/conversations') return _json(conversations, paged: true);
  for (final c in conversations) {
    if (path == '/conversations/${c['id']}') return _json(c);
    if (path == '/conversations/${c['id']}/messages') {
      return _json(c['id'] == 1 ? thread : <Object>[], paged: true);
    }
  }
  if (path == '/notifications') return _json(notifications, paged: true);
  if (path == '/meta') return _json(<String, Object?>{});
  return _json(<Object>[], paged: true);
});
