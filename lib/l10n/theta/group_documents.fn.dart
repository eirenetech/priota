// HAND-WRITTEN Dart ports of the function messages in groupDocuments.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'group_documents.dart';

typedef GroupDocumentsFolderTakenFn = String Function(String name);
typedef GroupDocumentsFolderTakenRenameFn = String Function(String name);
typedef GroupDocumentsFileCountFn = String Function(num n);
typedef GroupDocumentsFolderActionsFn = String Function(String name);
typedef GroupDocumentsDeleteFolderTitleFn = String Function(String name, num n);
typedef GroupDocumentsDocumentActionsFn = String Function(String title);
typedef GroupDocumentsReplaceFileBehindFn = String Function(String title);
typedef GroupDocumentsDeleteDocumentDescriptionFn = String Function(
  String title,
);
typedef GroupDocumentsDocumentsTitleFn = String Function(String group);
typedef GroupDocumentsDropInFolderFn = String Function(String folder);
typedef GroupDocumentsUploadToFn = String Function(String folder);
typedef GroupDocumentsUploadingProgressFn = String Function(
  num done,
  num total,
);
typedef GroupDocumentsFolderUploadedFn = String Function(num n, String? folder);
typedef GroupDocumentsFolderSkippedFn = String Function(List<String> names);
typedef GroupDocumentsFolderTooBigFn = String Function(num max);
typedef GroupDocumentsDocumentCountFn = String Function(num n);
typedef GroupDocumentsAllDocumentsInFn = String Function(String group);
typedef GroupDocumentsPickFolderForFn = String Function(String name);

// ---- groupDocuments.folderTaken ----
// da (upstream, compiled): (name) => `Gruppen har allerede en mappe, der hedder ${name}.`
// en (upstream, compiled): (name) => `The group already has a folder called ${name}.`
// kl (upstream, compiled): (name) => `Mappi ${name} eqimattani pigineqareerpoq.`
String _daFolderTaken(String name) =>
    'Gruppen har allerede en mappe, der hedder $name.';
String _enFolderTaken(String name) =>
    'The group already has a folder called $name.';
String _klFolderTaken(String name) => 'Mappi $name eqimattani pigineqareerpoq.';

// ---- groupDocuments.folderTakenRename ----
// da (upstream, compiled): (name) => `Gruppen har allerede en mappe, der hedder ${name}. V\xE6lg et andet navn \u2014 mapper bliver ikke lagt sammen.`
// en (upstream, compiled): (name) => `The group already has a folder called ${name}. Choose another name, as folders aren't merged.`
// kl (upstream, compiled): (name) => `Mappi ${name} eqimattami pigineqareerpoq. Allamik atseruk \u2014 mappit ataatsimut ilineqassanngillat.`
String _daFolderTakenRename(String name) =>
    'Gruppen har allerede en mappe, der hedder $name. Vælg et andet navn — mapper bliver ikke lagt sammen.';
String _enFolderTakenRename(String name) =>
    "The group already has a folder called $name. Choose another name, as folders aren't merged.";
String _klFolderTakenRename(String name) =>
    'Mappi $name eqimattami pigineqareerpoq. Allamik atseruk — mappit ataatsimut ilineqassanngillat.';

// ---- groupDocuments.fileCount ----
// da (upstream, compiled): (n) => n === 1 ? "1 fil" : `${n} filer`
// en (upstream, compiled): (n) => n === 1 ? "1 file" : `${n} files`
// kl (upstream, compiled): (n) => n === 1 ? "fili 1" : `filit ${n}`
String _daFileCount(num n) => n == 1 ? '1 fil' : '$n filer';
String _enFileCount(num n) => n == 1 ? '1 file' : '$n files';
String _klFileCount(num n) => n == 1 ? 'fili 1' : 'filit $n';

// ---- groupDocuments.folderActions ----
// da (upstream, compiled): (name) => `Handlinger for mappen ${name}`
// en (upstream, compiled): (name) => `Actions for the folder ${name}`
// kl (upstream, compiled): (name) => `Mappi ${name}: iliuutsit`
String _daFolderActions(String name) => 'Handlinger for mappen $name';
String _enFolderActions(String name) => 'Actions for the folder $name';
String _klFolderActions(String name) => 'Mappi $name: iliuutsit';

// ---- groupDocuments.deleteFolderTitle ----
// da (upstream, compiled): (name, n) => n === 0 ? `Slet mappen ${name}?` : n === 1 ? `Slet mappen ${name} og filen i den?` : `Slet mappen ${name} og alle ${n} filer?`
// en (upstream, compiled): (name, n) => n === 0 ? `Delete the folder ${name}?` : n === 1 ? `Delete the folder ${name} and the file in it?` : `Delete the folder ${name} and all ${n} files?`
// kl (upstream, compiled): (name, n) => n === 0 ? `Mappi ${name} peerniarpiuk?` : n === 1 ? `Mappi ${name} filialu peerniarpigit?` : `Mappi ${name} filillu ${n}-t tamaasa peerniarpigit?`
String _daDeleteFolderTitle(String name, num n) => n == 0
    ? 'Slet mappen $name?'
    : n == 1
    ? 'Slet mappen $name og filen i den?'
    : 'Slet mappen $name og alle $n filer?';
String _enDeleteFolderTitle(String name, num n) => n == 0
    ? 'Delete the folder $name?'
    : n == 1
    ? 'Delete the folder $name and the file in it?'
    : 'Delete the folder $name and all $n files?';
String _klDeleteFolderTitle(String name, num n) => n == 0
    ? 'Mappi $name peerniarpiuk?'
    : n == 1
    ? 'Mappi $name filialu peerniarpigit?'
    : 'Mappi $name filillu $n-t tamaasa peerniarpigit?';

// ---- groupDocuments.documentActions ----
// da (upstream, compiled): (title) => `Handlinger for ${title}`
// en (upstream, compiled): (title) => `Actions for ${title}`
// kl (upstream, compiled): (title) => `${title}: iliuutsit`
String _daDocumentActions(String title) => 'Handlinger for $title';
String _enDocumentActions(String title) => 'Actions for $title';
String _klDocumentActions(String title) => '$title: iliuutsit';

// ---- groupDocuments.replaceFileBehind ----
// da (upstream, compiled): (title) => `Udskift filen bag ${title}`
// en (upstream, compiled): (title) => `Replace the file behind ${title}`
// kl (upstream, compiled): (title) => `${title}: fili taarseruk`
String _daReplaceFileBehind(String title) => 'Udskift filen bag $title';
String _enReplaceFileBehind(String title) => 'Replace the file behind $title';
String _klReplaceFileBehind(String title) => '$title: fili taarseruk';

// ---- groupDocuments.deleteDocumentDescription ----
// da (upstream, compiled): (title) => `"${title}" fjernes fra gruppens dokumenter. Det kan ikke fortrydes.`
// en (upstream, compiled): (title) => `"${title}" will be removed from the group's documents. This can't be undone.`
// kl (upstream, compiled): (title) => `"${title}" eqimattat allakkiaannit peerneqassaaq. Utertinneqarsinnaanngilaq.`
String _daDeleteDocumentDescription(String title) =>
    '"$title" fjernes fra gruppens dokumenter. Det kan ikke fortrydes.';
String _enDeleteDocumentDescription(String title) =>
    '"$title" will be removed from the group\'s documents. This can\'t be undone.';
String _klDeleteDocumentDescription(String title) =>
    '"$title" eqimattat allakkiaannit peerneqassaaq. Utertinneqarsinnaanngilaq.';

// ---- groupDocuments.documentsTitle ----
// da (upstream, compiled): (group) => `Dokumenter \u2014 ${group}`
// en (upstream, compiled): (group) => `Documents \u2014 ${group}`
// kl (upstream, compiled): (group) => `Allagaatit \u2014 ${klCase(group, "-mi", "-imi")}`
String _daDocumentsTitle(String group) => 'Dokumenter — $group';
String _enDocumentsTitle(String group) => 'Documents — $group';
String _klDocumentsTitle(String group) =>
    'Allagaatit — ${klCase(group, '-mi', '-imi')}';

// ---- groupDocuments.dropInFolder ----
// da (upstream, compiled): (folder) => `Slip filerne i ${folder}`
// en (upstream, compiled): (folder) => `Drop the files in ${folder}`
// kl (upstream, compiled): (folder) => `Filit uunga iperakkit: ${folder}`
String _daDropInFolder(String folder) => 'Slip filerne i $folder';
String _enDropInFolder(String folder) => 'Drop the files in $folder';
String _klDropInFolder(String folder) => 'Filit uunga iperakkit: $folder';

// ---- groupDocuments.uploadTo ----
// da (upstream, compiled): (folder) => `Upload til ${folder}`
// en (upstream, compiled): (folder) => `Upload to ${folder}`
// kl (upstream, compiled): (folder) => `Uunga ilisigit: ${folder}`
String _daUploadTo(String folder) => 'Upload til $folder';
String _enUploadTo(String folder) => 'Upload to $folder';
String _klUploadTo(String folder) => 'Uunga ilisigit: $folder';

// ---- groupDocuments.uploadingProgress ----
// da (upstream, compiled): (done, total) => `Uploader ${done} af ${total} filer\u2026`
// en (upstream, compiled): (done, total) => `Uploading ${done} of ${total} files\u2026`
// kl (upstream, compiled): (done, total) => `Uploader ${done} af ${total} filer\u2026`
String _daUploadingProgress(num done, num total) =>
    'Uploader $done af $total filer…';
String _enUploadingProgress(num done, num total) =>
    'Uploading $done of $total files…';
String _klUploadingProgress(num done, num total) =>
    'Ilineqarpoq: $done/$total…';

// ---- groupDocuments.folderUploaded ----
// da (upstream, compiled): (n, folder) => `${n === 1 ? "1 fil" : `${n} filer`} lagt op${folder ? ` i ${folder}` : ""}.`
// en (upstream, compiled): (n, folder) => `${n === 1 ? "1 file" : `${n} files`} uploaded${folder ? ` to ${folder}` : ""}.`
// kl (upstream, compiled): (n, folder) => `${n === 1 ? "1 fil" : `${n} filer`} lagt op${folder ? ` i ${folder}` : ""}.`
String _daFolderUploaded(num n, String? folder) =>
    '${n == 1 ? '1 fil' : '$n filer'} lagt op${folder != null && folder.isNotEmpty ? ' i $folder' : ''}.';
String _enFolderUploaded(num n, String? folder) =>
    '${n == 1 ? '1 file' : '$n files'} uploaded${folder != null && folder.isNotEmpty ? ' to $folder' : ''}.';
String _klFolderUploaded(num n, String? folder) =>
    '${n == 1 ? 'Fili 1 ilineqarpoq' : 'Filit $n ilineqarput'}${folder != null && folder.isNotEmpty ? ': $folder' : ''}.';

// ---- groupDocuments.folderSkipped ----
// da (upstream, compiled): (names) => `${names.length === 1 ? "1 fil" : `${names.length} filer`} kunne ikke l\xE6gges op, tjek at filtypen er tilladt: ${names.join(", ")}.`
// en (upstream, compiled): (names) => `${names.length === 1 ? "1 file" : `${names.length} files`} could not be uploaded, check that the file type is allowed: ${names.join(", ")}.`
// kl (upstream, compiled): (names) => `${names.length === 1 ? "1 fil" : `${names.length} filer`} kunne ikke l\xE6gges op, tjek at filtypen er tilladt: ${names.join(", ")}.`
String _daFolderSkipped(List<String> names) =>
    '${names.length == 1 ? '1 fil' : '${names.length} filer'} kunne ikke lægges op, tjek at filtypen er tilladt: ${names.join(', ')}.';
String _enFolderSkipped(List<String> names) =>
    '${names.length == 1 ? '1 file' : '${names.length} files'} could not be uploaded, check that the file type is allowed: ${names.join(', ')}.';
String _klFolderSkipped(List<String> names) =>
    'Filit makku ilineqarsinnaanngillat, filip suussusaa akuerisaanersoq misissoruk: ${names.join(', ')}.';

// ---- groupDocuments.folderTooBig ----
// da (upstream, compiled): (max) => `Der kan h\xF8jst l\xE6gges ${max} filer op ad gangen. Del mappen op, og l\xE6g den op i flere omgange.`
// en (upstream, compiled): (max) => `At most ${max} files can be uploaded at a time. Split the folder up and upload it in several goes.`
// kl (upstream, compiled): (max) => `Der kan h\xF8jst l\xE6gges ${max} filer op ad gangen. Del mappen op, og l\xE6g den op i flere omgange.`
String _daFolderTooBig(num max) =>
    'Der kan højst lægges $max filer op ad gangen. Del mappen op, og læg den op i flere omgange.';
String _enFolderTooBig(num max) =>
    'At most $max files can be uploaded at a time. Split the folder up and upload it in several goes.';
String _klFolderTooBig(num max) =>
    'Filit $max-it amerlanerpaamik ataatsikkut ilineqarsinnaapput. Mappi agguaruk, arlaleriarlutillu iliguk.';

// ---- groupDocuments.documentCount ----
// da (upstream, compiled): (n) => n === 1 ? "1 dokument" : `${n} dokumenter`
// en (upstream, compiled): (n) => n === 1 ? "1 document" : `${n} documents`
// kl (upstream, compiled): (n) => n === 1 ? "allakkiaq 1" : `allakkiat ${n}`
String _daDocumentCount(num n) => n == 1 ? '1 dokument' : '$n dokumenter';
String _enDocumentCount(num n) => n == 1 ? '1 document' : '$n documents';
String _klDocumentCount(num n) => n == 1 ? 'allakkiaq 1' : 'allakkiat $n';

// ---- groupDocuments.allDocumentsIn ----
// da (upstream, compiled): (group) => `\u2190 Alle dokumenter i ${group}`
// en (upstream, compiled): (group) => `\u2190 All documents in ${group}`
// kl (upstream, compiled): (group) => `\u2190 ${group}: allakkiat tamaasa`
String _daAllDocumentsIn(String group) => '← Alle dokumenter i $group';
String _enAllDocumentsIn(String group) => '← All documents in $group';
String _klAllDocumentsIn(String group) => '← $group: allakkiat tamaasa';

// ---- groupDocuments.pickFolderFor ----
// da (upstream, compiled): (name) => `V\xE6lg en mappe til ${name}.`
// en (upstream, compiled): (name) => `Choose a folder for ${name}.`
// kl (upstream, compiled): (name) => `V\xE6lg en mappe til ${name}.`
String _daPickFolderFor(String name) => 'Vælg en mappe til $name.';
String _enPickFolderFor(String name) => 'Choose a folder for $name.';
String _klPickFolderFor(String name) => 'Mappimik toqqaagit: $name';
