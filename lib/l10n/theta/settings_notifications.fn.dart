// HAND-WRITTEN Dart ports of the function messages in settingsNotifications.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'settings_notifications.dart';

typedef SettingsNotificationsInAppForFn = String Function(String category);
typedef SettingsNotificationsHourOptionFn = String Function(String hh);
typedef SettingsNotificationsPushIsFn = String Function(String state);
typedef SettingsNotificationsEmailIsFn = String Function(String state);
typedef SettingsNotificationsRemoveOverrideForFn = String Function(
  String? group,
);

// ---- settingsNotifications.inAppFor ----
// da (upstream, compiled): (category) => `I appen: ${category}`
// en (upstream, compiled): (category) => `In the app: ${category}`
// kl (upstream, compiled): (category) => `App-imi: ${category}`
String _daInAppFor(String category) => 'I appen: $category';
String _enInAppFor(String category) => 'In the app: $category';
String _klInAppFor(String category) => 'App-imi: $category';

// ---- settingsNotifications.hourOption ----
// da (upstream, compiled): (hh) => `kl. ${hh}:00`
// en (upstream, compiled): (hh) => `${hh}:00`
// kl (upstream, compiled): (hh) => `nal. ${hh}:00`
String _daHourOption(String hh) => 'kl. $hh:00';
String _enHourOption(String hh) => '$hh:00';
String _klHourOption(String hh) => 'nal. $hh:00';

// ---- settingsNotifications.pushIs ----
// da (upstream, compiled): (state) => `Push: ${state}`
// en (upstream, compiled): (state) => `Push: ${state}`
// kl (upstream, compiled): (state) => `Push: ${state}`
String _daPushIs(String state) => 'Push: $state';
String _enPushIs(String state) => 'Push: $state';
String _klPushIs(String state) => 'Push: $state';

// ---- settingsNotifications.emailIs ----
// da (upstream, compiled): (state) => `Email: ${state}`
// en (upstream, compiled): (state) => `Email: ${state}`
// kl (upstream, compiled): (state) => `E-mail: ${state}`
String _daEmailIs(String state) => 'Email: $state';
String _enEmailIs(String state) => 'Email: $state';
String _klEmailIs(String state) => 'E-mail: $state';

// ---- settingsNotifications.removeOverrideFor ----
// da (upstream, compiled): (group) => `Fjern indstilling for ${group ?? "gruppe"}`
// en (upstream, compiled): (group) => `Remove setting for ${group ?? "group"}`
// kl (upstream, compiled): (group) => `${group ?? "Eqimattat"}: inissiiffik peeruk`
String _daRemoveOverrideFor(String? group) =>
    'Fjern indstilling for ${group ?? 'gruppe'}';
String _enRemoveOverrideFor(String? group) =>
    'Remove setting for ${group ?? 'group'}';
String _klRemoveOverrideFor(String? group) =>
    '${group ?? 'Eqimattat'}: inissiiffik peeruk';
