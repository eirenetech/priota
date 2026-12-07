// HAND-WRITTEN Dart ports of the function messages in connectedApps.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'connected_apps.dart';

typedef ConnectedAppsViaFn = String Function(Object? a0);
typedef ConnectedAppsViaTitleFn = String Function(Object? a0);
typedef ConnectedAppsPostedByAppFn = String Function(Object? a0);
typedef ConnectedAppsCommentedByAppFn = String Function(Object? a0);
typedef ConnectedAppsCardLabelFn = String Function(Object? a0);
typedef ConnectedAppsGrantedOnFn = String Function(Object? a0);
typedef ConnectedAppsRemoveConfirmTitleFn = String Function(Object? a0);
typedef ConnectedAppsRemoveConfirmBodyFn = String Function(Object? a0);

// ---- connectedApps.via ----
// da (upstream, compiled): (app) => `via ${app}`
// en (upstream, compiled): (app) => `via ${app}`
// kl (upstream, compiled): (app) => `via ${app}`
String _daVia(Object? a0) => todoMessage('connectedApps.via', [a0]);
String _enVia(Object? a0) => todoMessage('connectedApps.via', [a0]);
String _klVia(Object? a0) => todoMessage('connectedApps.via', [a0]);

// ---- connectedApps.viaTitle ----
// da (upstream, compiled): (app) => `Skrevet via ${app}`
// en (upstream, compiled): (app) => `Written via ${app}`
// kl (upstream, compiled): (app) => `Skrevet via ${app}`
String _daViaTitle(Object? a0) => todoMessage('connectedApps.viaTitle', [a0]);
String _enViaTitle(Object? a0) => todoMessage('connectedApps.viaTitle', [a0]);
String _klViaTitle(Object? a0) => todoMessage('connectedApps.viaTitle', [a0]);

// ---- connectedApps.postedByApp ----
// da (upstream, compiled): (app) => `Opslaget er skrevet af ${app}`
// en (upstream, compiled): (app) => `This post was written by ${app}`
// kl (upstream, compiled): (app) => `Opslaget er skrevet af ${app}`
String _daPostedByApp(Object? a0) => todoMessage('connectedApps.postedByApp', [a0]);
String _enPostedByApp(Object? a0) => todoMessage('connectedApps.postedByApp', [a0]);
String _klPostedByApp(Object? a0) => todoMessage('connectedApps.postedByApp', [a0]);

// ---- connectedApps.commentedByApp ----
// da (upstream, compiled): (app) => `Kommentaren er skrevet af ${app}`
// en (upstream, compiled): (app) => `This comment was written by ${app}`
// kl (upstream, compiled): (app) => `Kommentaren er skrevet af ${app}`
String _daCommentedByApp(Object? a0) => todoMessage('connectedApps.commentedByApp', [a0]);
String _enCommentedByApp(Object? a0) => todoMessage('connectedApps.commentedByApp', [a0]);
String _klCommentedByApp(Object? a0) => todoMessage('connectedApps.commentedByApp', [a0]);

// ---- connectedApps.cardLabel ----
// da (upstream, compiled): (app) => `Handlingsboks fra ${app}`
// en (upstream, compiled): (app) => `Card from ${app}`
// kl (upstream, compiled): (app) => `Handlingsboks fra ${app}`
String _daCardLabel(Object? a0) => todoMessage('connectedApps.cardLabel', [a0]);
String _enCardLabel(Object? a0) => todoMessage('connectedApps.cardLabel', [a0]);
String _klCardLabel(Object? a0) => todoMessage('connectedApps.cardLabel', [a0]);

// ---- connectedApps.grantedOn ----
// da (upstream, compiled): (date) => `Forbundet ${date}`
// en (upstream, compiled): (date) => `Connected ${date}`
// kl (upstream, compiled): (date) => `Forbundet ${date}`
String _daGrantedOn(Object? a0) => todoMessage('connectedApps.grantedOn', [a0]);
String _enGrantedOn(Object? a0) => todoMessage('connectedApps.grantedOn', [a0]);
String _klGrantedOn(Object? a0) => todoMessage('connectedApps.grantedOn', [a0]);

// ---- connectedApps.removeConfirmTitle ----
// da (upstream, compiled): (app) => `Fjern adgangen for ${app}?`
// en (upstream, compiled): (app) => `Remove ${app}'s access?`
// kl (upstream, compiled): (app) => `Fjern adgangen for ${app}?`
String _daRemoveConfirmTitle(Object? a0) => todoMessage('connectedApps.removeConfirmTitle', [a0]);
String _enRemoveConfirmTitle(Object? a0) => todoMessage('connectedApps.removeConfirmTitle', [a0]);
String _klRemoveConfirmTitle(Object? a0) => todoMessage('connectedApps.removeConfirmTitle', [a0]);

// ---- connectedApps.removeConfirmBody ----
// da (upstream, compiled): (app) => `${app} kan ikke l\xE6ngere logge dig ind uden at sp\xF8rge f\xF8rst, og kan ikke skrive opslag og kommentarer i dit navn. Det, du allerede har skrevet, bliver st\xE5ende.`
// en (upstream, compiled): (app) => `${app} will no longer be able to sign you in without asking first, and cannot write posts or comments in your name. What you have already written stays.`
// kl (upstream, compiled): (app) => `${app} kan ikke l\xE6ngere logge dig ind uden at sp\xF8rge f\xF8rst, og kan ikke skrive opslag og kommentarer i dit navn. Det, du allerede har skrevet, bliver st\xE5ende.`
String _daRemoveConfirmBody(Object? a0) => todoMessage('connectedApps.removeConfirmBody', [a0]);
String _enRemoveConfirmBody(Object? a0) => todoMessage('connectedApps.removeConfirmBody', [a0]);
String _klRemoveConfirmBody(Object? a0) => todoMessage('connectedApps.removeConfirmBody', [a0]);
