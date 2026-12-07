/// Which Theta instance the client talks to.
///
/// Override at build time, e.g. against stage:
///   flutter run --dart-define=THETA_URL=https://stage.theta.dk
const String kThetaUrl = String.fromEnvironment(
  'THETA_URL',
  defaultValue: 'https://app.theta.dk',
);

/// The JSON API lives under `/api/v1` on the same host as the web app.
final Uri kApiBase = Uri.parse('$kThetaUrl/api/v1/');

/// Sent as `X-Theta-Client` on every request. The backend requires a
/// non-empty value on mutations that are not bearer-authenticated (login).
/// This client names itself rather than borrowing the official app's name.
const String kClientId = 'priota/0.1';

/// Shown on the web under "Mine aktive logins", so this session is recognisable.
const String kUserAgent = 'Priota/0.1';

/// Resolves a possibly relative URL from the API (avatars, uploads, links)
/// against the Theta host.
String? resolveUrl(String? url) {
  if (url == null || url.isEmpty) return null;
  return Uri.parse(kThetaUrl).resolve(url).toString();
}

/// True for URLs on the Theta host, which may need the session token.
bool isThetaUrl(String url) {
  final u = Uri.tryParse(url);
  return u != null && u.host == Uri.parse(kThetaUrl).host;
}
