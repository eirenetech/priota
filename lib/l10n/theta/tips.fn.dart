// HAND-WRITTEN Dart ports of the function messages in tips.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'tips.dart';

typedef TipsTipsFn = String Function();

// ---- tips.tips ----
// da (upstream, compiled): () => [ "Under Indstillinger, Udseende kan du g\xF8re teksten st\xF8rre eller mindre, sl\xE5 Ekstra tydelig tekst til eller v\xE6lge H\xF8j kontrast.", "Klokken \xF8verst p\xE5 en gruppes side bestemmer, hvorn\xE5r du f\xE5r notifikationer fra gruppen: ved alle nye opslag, kun n\xE5r det ang\xE5r dig, eller slet ikke.", "Skriv @ og et navn for at n\xE6vne nogen i et opslag eller en kommentar. S\xE5 f\xE5r de besked.", "Marker en tekst og tryk Ctrl+B for fed eller Ctrl+I for kursiv. Ctrl+K g\xF8r teksten til et link. P\xE5 en Mac er det Cmd.", "Du kan s\xE6tte et billede direkte ind i et opslag
// en (upstream, compiled): () => [ "Under Settings, Appearance you can make the text larger or smaller, turn on Extra clear text or choose High contrast.", "The bell at the top of a group's page decides when the group notifies you: on every new post, only when it concerns you, or not at all.", "Type @ and a name to mention someone in a post or a comment. They get a notification.", "Select some text and press Ctrl+B for bold or Ctrl+I for italics. Ctrl+K turns the text into a link. On a Mac it is Cmd.", "You can paste a picture straight into a post, a comment or a message with Ctrl+V.", "Start a post and leave the page, 
// kl (upstream, compiled): () => [ "Under Indstillinger, Udseende kan du g\xF8re teksten st\xF8rre eller mindre, sl\xE5 Ekstra tydelig tekst til eller v\xE6lge H\xF8j kontrast.", "Klokken \xF8verst p\xE5 en gruppes side bestemmer, hvorn\xE5r du f\xE5r notifikationer fra gruppen: ved alle nye opslag, kun n\xE5r det ang\xE5r dig, eller slet ikke.", "Skriv @ og et navn for at n\xE6vne nogen i et opslag eller en kommentar. S\xE5 f\xE5r de besked.", "Marker en tekst og tryk Ctrl+B for fed eller Ctrl+I for kursiv. Ctrl+K g\xF8r teksten til et link. P\xE5 en Mac er det Cmd.", "Du kan s\xE6tte et billede direkte ind i et opslag
String _daTips() => todoMessage('tips.tips', []);
String _enTips() => todoMessage('tips.tips', []);
String _klTips() => todoMessage('tips.tips', []);
