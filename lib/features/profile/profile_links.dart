// Ported from upstream next-app/lib/profileLinks.ts and lib/locationHref.ts.

import 'package:priota/features/profile/models.dart';

const maxProfileLinks = 10;
const profileLinkUrlMax = 500;
const profileLinkLabelMax = 60;

/// A typed address as a link: `eksempel.dk` gets `https://`; anything but
/// http(s), or with a user name or password in it, is no link (null).
String? locationHref(String? raw) {
  final url = raw?.trim();
  if (url == null || url.isEmpty) return null;
  final hasScheme = RegExp(
    r'^[a-z][a-z0-9+.-]*:(?!\d)',
    caseSensitive: false,
  ).hasMatch(url);
  final withScheme = hasScheme ? url : 'https://$url';
  if (!RegExp(r'^https?://', caseSensitive: false).hasMatch(withScheme)) {
    return null;
  }
  final parsed = Uri.tryParse(withScheme);
  if (parsed == null || parsed.host.isEmpty || parsed.userInfo.isNotEmpty) {
    return null;
  }
  return parsed.toString();
}

/// One row of the links editor.
class ProfileLinkDraft {
  ProfileLinkDraft({this.url = '', this.label = ''});
  String url;
  String label;
}

List<ProfileLinkDraft> linkDrafts(List<ProfileLink> links) => [
  for (final l in links) ProfileLinkDraft(url: l.url, label: l.label ?? ''),
];

enum LinkProblem { missing, invalid, tooLong }

/// What is wrong with a row, or null. An empty row is dropped, not wrong.
LinkProblem? linkProblem(ProfileLinkDraft d) {
  if (d.url.trim().isEmpty) {
    return d.label.trim().isEmpty ? null : LinkProblem.missing;
  }
  final href = locationHref(d.url);
  if (href == null) return LinkProblem.invalid;
  return href.length > profileLinkUrlMax ? LinkProblem.tooLong : null;
}

/// The rows as the API takes them: empty rows dropped, trimmed.
List<ProfileLink> linksBody(List<ProfileLinkDraft> drafts) => [
  for (final d in drafts)
    if (d.url.trim().isNotEmpty || d.label.trim().isNotEmpty)
      ProfileLink(
        url: d.url.trim(),
        label: d.label.trim().isEmpty ? null : d.label.trim(),
      ),
];

bool linksDiffer(List<ProfileLink> a, List<ProfileLink> b) {
  if (a.length != b.length) return true;
  for (var i = 0; i < a.length; i++) {
    if (a[i].url != b[i].url || a[i].label != b[i].label) return true;
  }
  return false;
}

/// An address as shown: host without `www.`, then the path, no trailing `/`.
String profileLinkText(String url) {
  final u = Uri.tryParse(url);
  if (u == null || u.host.isEmpty) return url;
  final rest = '${u.path}${u.hasQuery ? '?${u.query}' : ''}'.replaceFirst(
    RegExp(r'/$'),
    '',
  );
  final text = u.host.replaceFirst(RegExp(r'^www\.'), '') + rest;
  try {
    return Uri.decodeFull(text);
  } catch (_) {
    return text;
  }
}
