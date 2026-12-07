// HAND-WRITTEN Dart ports of the function messages in cDelete.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_delete.dart';

typedef CDeletePostsAndMessagesFn = String Function(Object? a0, Object? a1);
typedef CDeleteDocumentsAndEventsFn = String Function(Object? a0, Object? a1);
typedef CDeleteCodeIntroFn = String Function(Object? a0);

// ---- cDelete.postsAndMessages ----
// da (upstream, compiled): (posts, messages) => `Dine ${posts} opslag og kommentarer og ${messages} beskeder bliver erstattet af "slettet". Andres svar bliver st\xE5ende.`
// en (upstream, compiled): (posts, messages) => `Your ${posts} ${posts === 1 ? "post or comment" : "posts and comments"} and ${messages} ${messages === 1 ? "message" : "messages"} will be replaced by "deleted". Other people's replies stay.`
// kl (upstream, compiled): (posts, messages) => `Allagarsiussatit oqaaseqaatitillu ${posts} oqariartuutitillu ${messages} "slettet"-imik taarserneqassapput. Allat akissutaat uninngassapput.`
String _daPostsAndMessages(Object? a0, Object? a1) => todoMessage('cDelete.postsAndMessages', [a0, a1]);
String _enPostsAndMessages(Object? a0, Object? a1) => todoMessage('cDelete.postsAndMessages', [a0, a1]);
String _klPostsAndMessages(Object? a0, Object? a1) => todoMessage('cDelete.postsAndMessages', [a0, a1]);

// ---- cDelete.documentsAndEvents ----
// da (upstream, compiled): (documents, events) => `Dine ${documents} dokumenter og ${events} begivenheder bliver slettet helt \u2014 ogs\xE5 andres tilmeldinger.`
// en (upstream, compiled): (documents, events) => `Your ${documents} ${documents === 1 ? "document" : "documents"} and ${events} ${events === 1 ? "event" : "events"} will be deleted completely \u2014 including other people's sign-ups.`
// kl (upstream, compiled): (documents, events) => `Allakkiatit ${documents} pisussatillu ${events} tamakkiisumik peerneqassapput \u2014 allat nalunaarnerilu ilanngullugit.`
String _daDocumentsAndEvents(Object? a0, Object? a1) => todoMessage('cDelete.documentsAndEvents', [a0, a1]);
String _enDocumentsAndEvents(Object? a0, Object? a1) => todoMessage('cDelete.documentsAndEvents', [a0, a1]);
String _klDocumentsAndEvents(Object? a0, Object? a1) => todoMessage('cDelete.documentsAndEvents', [a0, a1]);

// ---- cDelete.codeIntro ----
// da (upstream, compiled): (email) => `Du har ingen adgangskode, s\xE5 du bekr\xE6fter med en kode, som vi sender til ${email}.`
// en (upstream, compiled): (email) => `You don't have a password, so you confirm with a code we send to ${email}.`
// kl (upstream, compiled): (email) => `Isissutissaqanngilatit taamaammat kodi ${klCase(email, "-mi", "-imi")} nassiussarput uppernarsassavat.`
String _daCodeIntro(Object? a0) => todoMessage('cDelete.codeIntro', [a0]);
String _enCodeIntro(Object? a0) => todoMessage('cDelete.codeIntro', [a0]);
String _klCodeIntro(Object? a0) => todoMessage('cDelete.codeIntro', [a0]);
