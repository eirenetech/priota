// HAND-WRITTEN Dart ports of the function messages in cDelete.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_delete.dart';

typedef CDeletePostsAndMessagesFn = String Function(num posts, num messages);
typedef CDeleteDocumentsAndEventsFn = String Function(
  num documents,
  num events,
);
typedef CDeleteCodeIntroFn = String Function(String email);

// ---- cDelete.postsAndMessages ----
String _daPostsAndMessages(num posts, num messages) =>
    'Dine $posts opslag og kommentarer og $messages beskeder bliver erstattet af "slettet". Andres svar bliver stående.';
String _enPostsAndMessages(num posts, num messages) =>
    'Your $posts ${posts == 1 ? 'post or comment' : 'posts and comments'} and $messages ${messages == 1 ? 'message' : 'messages'} will be replaced by "deleted". Other people\'s replies stay.';
String _klPostsAndMessages(num posts, num messages) =>
    'Allagarsiussatit oqaaseqaatitillu $posts oqariartuutitillu $messages "slettet"-imik taarserneqassapput. Allat akissutaat uninngassapput.';

// ---- cDelete.documentsAndEvents ----
String _daDocumentsAndEvents(num documents, num events) =>
    'Dine $documents dokumenter og $events begivenheder bliver slettet helt — også andres tilmeldinger.';
String _enDocumentsAndEvents(num documents, num events) =>
    'Your $documents ${documents == 1 ? 'document' : 'documents'} and $events ${events == 1 ? 'event' : 'events'} will be deleted completely — including other people\'s sign-ups.';
String _klDocumentsAndEvents(num documents, num events) =>
    'Allakkiatit $documents pisussatillu $events tamakkiisumik peerneqassapput — allat nalunaarnerilu ilanngullugit.';

// ---- cDelete.codeIntro ----
String _daCodeIntro(String email) =>
    'Du har ingen adgangskode, så du bekræfter med en kode, som vi sender til $email.';
String _enCodeIntro(String email) =>
    "You don't have a password, so you confirm with a code we send to $email.";
String _klCodeIntro(String email) =>
    'Isissutissaqanngilatit taamaammat kodi ${klCase(email, '-mi', '-imi')} nassiussarput uppernarsassavat.';
