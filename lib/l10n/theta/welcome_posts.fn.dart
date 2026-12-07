// HAND-WRITTEN Dart ports of the function messages in welcomePosts.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'welcome_posts.dart';

typedef WelcomePostsWelcomeHelloFn = String Function(String? firstName);

// ---- welcomePosts.welcomeHello ----
// da (upstream, compiled): (firstName) => firstName ? `Hej ${firstName} - velkommen til Theta. Vi anbefaler at du udfylder din profil, s\xE5 andre medlemmer nemmere kan genkende dig.` : "Hej og velkommen til Theta. Vi anbefaler at du udfylder din profil, s\xE5 andre medlemmer nemmere kan genkende dig."
// en (upstream, compiled): (firstName) => firstName ? `Hi ${firstName} - welcome to Theta. We recommend filling in your profile, so other members can recognise you more easily.` : "Hi and welcome to Theta. We recommend filling in your profile, so other members can recognise you more easily."
// kl (upstream, compiled): (firstName) => firstName ? `Hej ${firstName} - velkommen til Theta. Vi anbefaler at du udfylder din profil, s\xE5 andre medlemmer nemmere kan genkende dig.` : "Hej og velkommen til Theta. Vi anbefaler at du udfylder din profil, s\xE5 andre medlemmer nemmere kan genkende dig."
String _daWelcomeHello(String? firstName) =>
    firstName != null && firstName.isNotEmpty
    ? 'Hej $firstName - velkommen til Theta. Vi anbefaler at du udfylder din profil, så andre medlemmer nemmere kan genkende dig.'
    : 'Hej og velkommen til Theta. Vi anbefaler at du udfylder din profil, så andre medlemmer nemmere kan genkende dig.';
String _enWelcomeHello(String? firstName) =>
    firstName != null && firstName.isNotEmpty
    ? 'Hi $firstName - welcome to Theta. We recommend filling in your profile, so other members can recognise you more easily.'
    : 'Hi and welcome to Theta. We recommend filling in your profile, so other members can recognise you more easily.';
String _klWelcomeHello(String? firstName) =>
    firstName != null && firstName.isNotEmpty
    ? 'Aluu $firstName - Theta-mut tikilluarit. Profilit immersoqqullugu kaammattuutigaarput, ilaasortat allat ilisarisinnaaqqullutit.'
    : 'Aluu, Theta-mut tikilluarit. Profilit immersoqqullugu kaammattuutigaarput, ilaasortat allat ilisarisinnaaqqullutit.';
