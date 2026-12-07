// HAND-WRITTEN Dart ports of the function messages in connectedApps.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'connected_apps.dart';

typedef ConnectedAppsViaFn = String Function(String app);
typedef ConnectedAppsViaTitleFn = String Function(String app);
typedef ConnectedAppsPostedByAppFn = String Function(String app);
typedef ConnectedAppsCommentedByAppFn = String Function(String app);
typedef ConnectedAppsCardLabelFn = String Function(String app);
typedef ConnectedAppsGrantedOnFn = String Function(String date);
typedef ConnectedAppsRemoveConfirmTitleFn = String Function(String app);
typedef ConnectedAppsRemoveConfirmBodyFn = String Function(String app);

// ---- connectedApps.via ----
String _daVia(String app) => 'via $app';
String _enVia(String app) => 'via $app';
String _klVia(String app) => '$app aqqutigalugu';

// ---- connectedApps.viaTitle ----
String _daViaTitle(String app) => 'Skrevet via $app';
String _enViaTitle(String app) => 'Written via $app';
String _klViaTitle(String app) => '$app aqqutigalugu allanneqarpoq';

// ---- connectedApps.postedByApp ----
String _daPostedByApp(String app) => 'Opslaget er skrevet af $app';
String _enPostedByApp(String app) => 'This post was written by $app';
String _klPostedByApp(String app) => 'Allakkat $app-mit allanneqarpoq';

// ---- connectedApps.commentedByApp ----
String _daCommentedByApp(String app) => 'Kommentaren er skrevet af $app';
String _enCommentedByApp(String app) => 'This comment was written by $app';
String _klCommentedByApp(String app) => 'Oqaaseqaat $app-mit allanneqarpoq';

// ---- connectedApps.cardLabel ----
String _daCardLabel(String app) => 'Handlingsboks fra $app';
String _enCardLabel(String app) => 'Card from $app';
String _klCardLabel(String app) => '$app-mit kort';

// ---- connectedApps.grantedOn ----
String _daGrantedOn(String date) => 'Forbundet $date';
String _enGrantedOn(String date) => 'Connected $date';
String _klGrantedOn(String date) => 'Atassusiivoq $date';

// ---- connectedApps.removeConfirmTitle ----
String _daRemoveConfirmTitle(String app) => 'Fjern adgangen for $app?';
String _enRemoveConfirmTitle(String app) => "Remove $app's access?";
String _klRemoveConfirmTitle(String app) =>
    '$app-ip akuersissutaa peerniarpiuk?';

// ---- connectedApps.removeConfirmBody ----
String _daRemoveConfirmBody(String app) =>
    '$app kan ikke længere logge dig ind uden at spørge først, og kan ikke skrive opslag og kommentarer i dit navn. Det, du allerede har skrevet, bliver stående.';
String _enRemoveConfirmBody(String app) =>
    '$app will no longer be able to sign you in without asking first, and cannot write posts or comments in your name. What you have already written stays.';
String _klRemoveConfirmBody(String app) =>
    '$app apeqqueqqaarani iserfigisinnaajunnaassavaatit, atinnillu allagarsiussanik oqaaseqaatinillu allassinnaajunnaassalluni. Allareersimasatit sinneqassapput.';
