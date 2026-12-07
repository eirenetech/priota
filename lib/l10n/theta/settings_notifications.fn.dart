// HAND-WRITTEN Dart ports of the function messages in settingsNotifications.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'settings_notifications.dart';

typedef SettingsNotificationsInAppForFn = String Function(Object? a0);
typedef SettingsNotificationsHourOptionFn = String Function(Object? a0);
typedef SettingsNotificationsPushIsFn = String Function(Object? a0);
typedef SettingsNotificationsEmailIsFn = String Function(Object? a0);
typedef SettingsNotificationsRemoveOverrideForFn = String Function(Object? a0);

// ---- settingsNotifications.inAppFor ----
// da (upstream, compiled): (category) => `I appen: ${category}`
// en (upstream, compiled): (category) => `In the app: ${category}`
// kl (upstream, compiled): (category) => `App-imi: ${category}`
String _daInAppFor(Object? a0) => todoMessage('settingsNotifications.inAppFor', [a0]);
String _enInAppFor(Object? a0) => todoMessage('settingsNotifications.inAppFor', [a0]);
String _klInAppFor(Object? a0) => todoMessage('settingsNotifications.inAppFor', [a0]);

// ---- settingsNotifications.hourOption ----
// da (upstream, compiled): (hh) => `kl. ${hh}:00`
// en (upstream, compiled): (hh) => `${hh}:00`
// kl (upstream, compiled): (hh) => `nal. ${hh}:00`
String _daHourOption(Object? a0) => todoMessage('settingsNotifications.hourOption', [a0]);
String _enHourOption(Object? a0) => todoMessage('settingsNotifications.hourOption', [a0]);
String _klHourOption(Object? a0) => todoMessage('settingsNotifications.hourOption', [a0]);

// ---- settingsNotifications.pushIs ----
// da (upstream, compiled): (state) => `Push: ${state}`
// en (upstream, compiled): (state) => `Push: ${state}`
// kl (upstream, compiled): (state) => `Push: ${state}`
String _daPushIs(Object? a0) => todoMessage('settingsNotifications.pushIs', [a0]);
String _enPushIs(Object? a0) => todoMessage('settingsNotifications.pushIs', [a0]);
String _klPushIs(Object? a0) => todoMessage('settingsNotifications.pushIs', [a0]);

// ---- settingsNotifications.emailIs ----
// da (upstream, compiled): (state) => `Email: ${state}`
// en (upstream, compiled): (state) => `Email: ${state}`
// kl (upstream, compiled): (state) => `E-mail: ${state}`
String _daEmailIs(Object? a0) => todoMessage('settingsNotifications.emailIs', [a0]);
String _enEmailIs(Object? a0) => todoMessage('settingsNotifications.emailIs', [a0]);
String _klEmailIs(Object? a0) => todoMessage('settingsNotifications.emailIs', [a0]);

// ---- settingsNotifications.removeOverrideFor ----
// da (upstream, compiled): (group) => `Fjern indstilling for ${group ?? "gruppe"}`
// en (upstream, compiled): (group) => `Remove setting for ${group ?? "group"}`
// kl (upstream, compiled): (group) => `${group ?? "Eqimattat"}: inissiiffik peeruk`
String _daRemoveOverrideFor(Object? a0) => todoMessage('settingsNotifications.removeOverrideFor', [a0]);
String _enRemoveOverrideFor(Object? a0) => todoMessage('settingsNotifications.removeOverrideFor', [a0]);
String _klRemoveOverrideFor(Object? a0) => todoMessage('settingsNotifications.removeOverrideFor', [a0]);
