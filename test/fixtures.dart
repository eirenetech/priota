// Response bodies shaped like backend/openapi.json in osogdata/theta.
// Avatar URLs are empty so widget tests never touch the network.

const avatar = {'small': '', 'medium': '', 'large': ''};

Map<String, dynamic> user(int id, String name) => {
  'id': id,
  'name': name,
  'avatar': avatar,
  'isBot': false,
};

final meJson = {
  ...user(1, 'Test Testesen'),
  'firstName': 'Test',
  'lastName': 'Testesen',
  'email': 'test@example.org',
  'hasPassword': true,
  'badges': {
    'unreadNotificationCount': 3,
    'unreadConversationCount': 1,
    'unreadMessageCount': 2,
    'hasUnseenDmActivity': false,
  },
  'can': {'createGroup': true, 'administerSite': false, 'invite': true},
  'locale': 'da',
};

Map<String, dynamic> postJson(
  int id, {
  String title = 'Fællesspisning fredag',
}) => {
  'id': id,
  'group': {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'},
  'author': user(2, 'Anna Andersen'),
  'authorAffiliation': null,
  'isAnonymous': false,
  'anonymousAuthorRef': null,
  'title': title,
  'bodyHtml': '<p>Hej <strong>alle</strong></p>',
  'bodyFormat': 1,
  'bodyBlocks': [
    {
      'type': 'paragraph',
      'content': [
        {'type': 'text', 'text': 'Hej '},
        {
          'type': 'strong',
          'content': [
            {'type': 'text', 'text': 'alle'},
          ],
        },
        {'type': 'text', 'text': ', se '},
        {
          'type': 'link',
          'href': 'https://example.org',
          'content': [
            {'type': 'text', 'text': 'her'},
          ],
        },
      ],
    },
    {
      'type': 'list',
      'ordered': false,
      'items': [
        [
          {
            'type': 'paragraph',
            'content': [
              {'type': 'text', 'text': 'Punkt et'},
            ],
          },
        ],
      ],
    },
  ],
  'excerpt': 'Hej alle, se her',
  'dismissedLinkPreviewUrl': null,
  'attachments': [],
  'polls': [],
  'createdAt': '2026-12-01T10:00:00.000Z',
  'publishedAt': '2026-12-01T10:00:00.000Z',
  'bumpedAt': '2026-12-01T10:00:00.000Z',
  'editedAt': null,
  'replyCount': 4,
  'reactions': {
    'counts': [
      {'emoji': '👍', 'count': 2, 'url': null, 'mine': true},
    ],
    'mine': '👍',
  },
  'comments': [],
  'isPinned': false,
  'isPublic': true,
  'isBookmarked': false,
  'viewerLastSeenAt': null,
  'unreadCommentCount': 1,
  'topLevelCommentCount': 3,
  'broadcast': null,
  'isHidden': false,
  'can': {'comment': true, 'react': true},
  'permalink': '/grupper/naboer/opslag/$id',
};

Map<String, dynamic> envelope(Object? data, {Map<String, dynamic>? page}) => {
  'data': data,
  'page': ?page,
  'meta': {'requestId': 'test'},
};
