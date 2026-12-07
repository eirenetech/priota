// HAND-WRITTEN Dart ports of the function messages in groupDocuments.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'group_documents.dart';

typedef GroupDocumentsFolderTakenFn = String Function(Object? a0);
typedef GroupDocumentsFolderTakenRenameFn = String Function(Object? a0);
typedef GroupDocumentsFileCountFn = String Function(Object? a0);
typedef GroupDocumentsFolderActionsFn = String Function(Object? a0);
typedef GroupDocumentsDeleteFolderTitleFn = String Function(Object? a0, Object? a1);
typedef GroupDocumentsDocumentActionsFn = String Function(Object? a0);
typedef GroupDocumentsReplaceFileBehindFn = String Function(Object? a0);
typedef GroupDocumentsDeleteDocumentDescriptionFn = String Function(Object? a0);
typedef GroupDocumentsDocumentsTitleFn = String Function(Object? a0);
typedef GroupDocumentsDropInFolderFn = String Function(Object? a0);
typedef GroupDocumentsUploadToFn = String Function(Object? a0);
typedef GroupDocumentsUploadingProgressFn = String Function(Object? a0, Object? a1);
typedef GroupDocumentsFolderUploadedFn = String Function(Object? a0, Object? a1);
typedef GroupDocumentsFolderSkippedFn = String Function(Object? a0);
typedef GroupDocumentsFolderTooBigFn = String Function(Object? a0);
typedef GroupDocumentsDocumentCountFn = String Function(Object? a0);
typedef GroupDocumentsAllDocumentsInFn = String Function(Object? a0);
typedef GroupDocumentsPickFolderForFn = String Function(Object? a0);

// ---- groupDocuments.folderTaken ----
// da (upstream, compiled): (name) => `Gruppen har allerede en mappe, der hedder ${name}.`
// en (upstream, compiled): (name) => `The group already has a folder called ${name}.`
// kl (upstream, compiled): (name) => `Mappi ${name} eqimattani pigineqareerpoq.`
String _daFolderTaken(Object? a0) => todoMessage('groupDocuments.folderTaken', [a0]);
String _enFolderTaken(Object? a0) => todoMessage('groupDocuments.folderTaken', [a0]);
String _klFolderTaken(Object? a0) => todoMessage('groupDocuments.folderTaken', [a0]);

// ---- groupDocuments.folderTakenRename ----
// da (upstream, compiled): (name) => `Gruppen har allerede en mappe, der hedder ${name}. V\xE6lg et andet navn \u2014 mapper bliver ikke lagt sammen.`
// en (upstream, compiled): (name) => `The group already has a folder called ${name}. Choose another name, as folders aren't merged.`
// kl (upstream, compiled): (name) => `Mappi ${name} eqimattami pigineqareerpoq. Allamik atseruk \u2014 mappit ataatsimut ilineqassanngillat.`
String _daFolderTakenRename(Object? a0) => todoMessage('groupDocuments.folderTakenRename', [a0]);
String _enFolderTakenRename(Object? a0) => todoMessage('groupDocuments.folderTakenRename', [a0]);
String _klFolderTakenRename(Object? a0) => todoMessage('groupDocuments.folderTakenRename', [a0]);

// ---- groupDocuments.fileCount ----
// da (upstream, compiled): (n) => n === 1 ? "1 fil" : `${n} filer`
// en (upstream, compiled): (n) => n === 1 ? "1 file" : `${n} files`
// kl (upstream, compiled): (n) => n === 1 ? "fili 1" : `filit ${n}`
String _daFileCount(Object? a0) => todoMessage('groupDocuments.fileCount', [a0]);
String _enFileCount(Object? a0) => todoMessage('groupDocuments.fileCount', [a0]);
String _klFileCount(Object? a0) => todoMessage('groupDocuments.fileCount', [a0]);

// ---- groupDocuments.folderActions ----
// da (upstream, compiled): (name) => `Handlinger for mappen ${name}`
// en (upstream, compiled): (name) => `Actions for the folder ${name}`
// kl (upstream, compiled): (name) => `Mappi ${name}: iliuutsit`
String _daFolderActions(Object? a0) => todoMessage('groupDocuments.folderActions', [a0]);
String _enFolderActions(Object? a0) => todoMessage('groupDocuments.folderActions', [a0]);
String _klFolderActions(Object? a0) => todoMessage('groupDocuments.folderActions', [a0]);

// ---- groupDocuments.deleteFolderTitle ----
// da (upstream, compiled): (name, n) => n === 0 ? `Slet mappen ${name}?` : n === 1 ? `Slet mappen ${name} og filen i den?` : `Slet mappen ${name} og alle ${n} filer?`
// en (upstream, compiled): (name, n) => n === 0 ? `Delete the folder ${name}?` : n === 1 ? `Delete the folder ${name} and the file in it?` : `Delete the folder ${name} and all ${n} files?`
// kl (upstream, compiled): (name, n) => n === 0 ? `Mappi ${name} peerniarpiuk?` : n === 1 ? `Mappi ${name} filialu peerniarpigit?` : `Mappi ${name} filillu ${n}-t tamaasa peerniarpigit?`
String _daDeleteFolderTitle(Object? a0, Object? a1) => todoMessage('groupDocuments.deleteFolderTitle', [a0, a1]);
String _enDeleteFolderTitle(Object? a0, Object? a1) => todoMessage('groupDocuments.deleteFolderTitle', [a0, a1]);
String _klDeleteFolderTitle(Object? a0, Object? a1) => todoMessage('groupDocuments.deleteFolderTitle', [a0, a1]);

// ---- groupDocuments.documentActions ----
// da (upstream, compiled): (title) => `Handlinger for ${title}`
// en (upstream, compiled): (title) => `Actions for ${title}`
// kl (upstream, compiled): (title) => `${title}: iliuutsit`
String _daDocumentActions(Object? a0) => todoMessage('groupDocuments.documentActions', [a0]);
String _enDocumentActions(Object? a0) => todoMessage('groupDocuments.documentActions', [a0]);
String _klDocumentActions(Object? a0) => todoMessage('groupDocuments.documentActions', [a0]);

// ---- groupDocuments.replaceFileBehind ----
// da (upstream, compiled): (title) => `Udskift filen bag ${title}`
// en (upstream, compiled): (title) => `Replace the file behind ${title}`
// kl (upstream, compiled): (title) => `${title}: fili taarseruk`
String _daReplaceFileBehind(Object? a0) => todoMessage('groupDocuments.replaceFileBehind', [a0]);
String _enReplaceFileBehind(Object? a0) => todoMessage('groupDocuments.replaceFileBehind', [a0]);
String _klReplaceFileBehind(Object? a0) => todoMessage('groupDocuments.replaceFileBehind', [a0]);

// ---- groupDocuments.deleteDocumentDescription ----
// da (upstream, compiled): (title) => `"${title}" fjernes fra gruppens dokumenter. Det kan ikke fortrydes.`
// en (upstream, compiled): (title) => `"${title}" will be removed from the group's documents. This can't be undone.`
// kl (upstream, compiled): (title) => `"${title}" eqimattat allakkiaannit peerneqassaaq. Utertinneqarsinnaanngilaq.`
String _daDeleteDocumentDescription(Object? a0) => todoMessage('groupDocuments.deleteDocumentDescription', [a0]);
String _enDeleteDocumentDescription(Object? a0) => todoMessage('groupDocuments.deleteDocumentDescription', [a0]);
String _klDeleteDocumentDescription(Object? a0) => todoMessage('groupDocuments.deleteDocumentDescription', [a0]);

// ---- groupDocuments.documentsTitle ----
// da (upstream, compiled): (group) => `Dokumenter \u2014 ${group}`
// en (upstream, compiled): (group) => `Documents \u2014 ${group}`
// kl (upstream, compiled): (group) => `Allagaatit \u2014 ${klCase(group, "-mi", "-imi")}`
String _daDocumentsTitle(Object? a0) => todoMessage('groupDocuments.documentsTitle', [a0]);
String _enDocumentsTitle(Object? a0) => todoMessage('groupDocuments.documentsTitle', [a0]);
String _klDocumentsTitle(Object? a0) => todoMessage('groupDocuments.documentsTitle', [a0]);

// ---- groupDocuments.dropInFolder ----
// da (upstream, compiled): (folder) => `Slip filerne i ${folder}`
// en (upstream, compiled): (folder) => `Drop the files in ${folder}`
// kl (upstream, compiled): (folder) => `Filit uunga iperakkit: ${folder}`
String _daDropInFolder(Object? a0) => todoMessage('groupDocuments.dropInFolder', [a0]);
String _enDropInFolder(Object? a0) => todoMessage('groupDocuments.dropInFolder', [a0]);
String _klDropInFolder(Object? a0) => todoMessage('groupDocuments.dropInFolder', [a0]);

// ---- groupDocuments.uploadTo ----
// da (upstream, compiled): (folder) => `Upload til ${folder}`
// en (upstream, compiled): (folder) => `Upload to ${folder}`
// kl (upstream, compiled): (folder) => `Uunga ilisigit: ${folder}`
String _daUploadTo(Object? a0) => todoMessage('groupDocuments.uploadTo', [a0]);
String _enUploadTo(Object? a0) => todoMessage('groupDocuments.uploadTo', [a0]);
String _klUploadTo(Object? a0) => todoMessage('groupDocuments.uploadTo', [a0]);

// ---- groupDocuments.uploadingProgress ----
// da (upstream, compiled): (done, total) => `Uploader ${done} af ${total} filer\u2026`
// en (upstream, compiled): (done, total) => `Uploading ${done} of ${total} files\u2026`
// kl (upstream, compiled): (done, total) => `Uploader ${done} af ${total} filer\u2026`
String _daUploadingProgress(Object? a0, Object? a1) => todoMessage('groupDocuments.uploadingProgress', [a0, a1]);
String _enUploadingProgress(Object? a0, Object? a1) => todoMessage('groupDocuments.uploadingProgress', [a0, a1]);
String _klUploadingProgress(Object? a0, Object? a1) => todoMessage('groupDocuments.uploadingProgress', [a0, a1]);

// ---- groupDocuments.folderUploaded ----
// da (upstream, compiled): (n, folder) => `${n === 1 ? "1 fil" : `${n} filer`} lagt op${folder ? ` i ${folder}` : ""}.`
// en (upstream, compiled): (n, folder) => `${n === 1 ? "1 file" : `${n} files`} uploaded${folder ? ` to ${folder}` : ""}.`
// kl (upstream, compiled): (n, folder) => `${n === 1 ? "1 fil" : `${n} filer`} lagt op${folder ? ` i ${folder}` : ""}.`
String _daFolderUploaded(Object? a0, Object? a1) => todoMessage('groupDocuments.folderUploaded', [a0, a1]);
String _enFolderUploaded(Object? a0, Object? a1) => todoMessage('groupDocuments.folderUploaded', [a0, a1]);
String _klFolderUploaded(Object? a0, Object? a1) => todoMessage('groupDocuments.folderUploaded', [a0, a1]);

// ---- groupDocuments.folderSkipped ----
// da (upstream, compiled): (names) => `${names.length === 1 ? "1 fil" : `${names.length} filer`} kunne ikke l\xE6gges op, tjek at filtypen er tilladt: ${names.join(", ")}.`
// en (upstream, compiled): (names) => `${names.length === 1 ? "1 file" : `${names.length} files`} could not be uploaded, check that the file type is allowed: ${names.join(", ")}.`
// kl (upstream, compiled): (names) => `${names.length === 1 ? "1 fil" : `${names.length} filer`} kunne ikke l\xE6gges op, tjek at filtypen er tilladt: ${names.join(", ")}.`
String _daFolderSkipped(Object? a0) => todoMessage('groupDocuments.folderSkipped', [a0]);
String _enFolderSkipped(Object? a0) => todoMessage('groupDocuments.folderSkipped', [a0]);
String _klFolderSkipped(Object? a0) => todoMessage('groupDocuments.folderSkipped', [a0]);

// ---- groupDocuments.folderTooBig ----
// da (upstream, compiled): (max) => `Der kan h\xF8jst l\xE6gges ${max} filer op ad gangen. Del mappen op, og l\xE6g den op i flere omgange.`
// en (upstream, compiled): (max) => `At most ${max} files can be uploaded at a time. Split the folder up and upload it in several goes.`
// kl (upstream, compiled): (max) => `Der kan h\xF8jst l\xE6gges ${max} filer op ad gangen. Del mappen op, og l\xE6g den op i flere omgange.`
String _daFolderTooBig(Object? a0) => todoMessage('groupDocuments.folderTooBig', [a0]);
String _enFolderTooBig(Object? a0) => todoMessage('groupDocuments.folderTooBig', [a0]);
String _klFolderTooBig(Object? a0) => todoMessage('groupDocuments.folderTooBig', [a0]);

// ---- groupDocuments.documentCount ----
// da (upstream, compiled): (n) => n === 1 ? "1 dokument" : `${n} dokumenter`
// en (upstream, compiled): (n) => n === 1 ? "1 document" : `${n} documents`
// kl (upstream, compiled): (n) => n === 1 ? "allakkiaq 1" : `allakkiat ${n}`
String _daDocumentCount(Object? a0) => todoMessage('groupDocuments.documentCount', [a0]);
String _enDocumentCount(Object? a0) => todoMessage('groupDocuments.documentCount', [a0]);
String _klDocumentCount(Object? a0) => todoMessage('groupDocuments.documentCount', [a0]);

// ---- groupDocuments.allDocumentsIn ----
// da (upstream, compiled): (group) => `\u2190 Alle dokumenter i ${group}`
// en (upstream, compiled): (group) => `\u2190 All documents in ${group}`
// kl (upstream, compiled): (group) => `\u2190 ${group}: allakkiat tamaasa`
String _daAllDocumentsIn(Object? a0) => todoMessage('groupDocuments.allDocumentsIn', [a0]);
String _enAllDocumentsIn(Object? a0) => todoMessage('groupDocuments.allDocumentsIn', [a0]);
String _klAllDocumentsIn(Object? a0) => todoMessage('groupDocuments.allDocumentsIn', [a0]);

// ---- groupDocuments.pickFolderFor ----
// da (upstream, compiled): (name) => `V\xE6lg en mappe til ${name}.`
// en (upstream, compiled): (name) => `Choose a folder for ${name}.`
// kl (upstream, compiled): (name) => `V\xE6lg en mappe til ${name}.`
String _daPickFolderFor(Object? a0) => todoMessage('groupDocuments.pickFolderFor', [a0]);
String _enPickFolderFor(Object? a0) => todoMessage('groupDocuments.pickFolderFor', [a0]);
String _klPickFolderFor(Object? a0) => todoMessage('groupDocuments.pickFolderFor', [a0]);
