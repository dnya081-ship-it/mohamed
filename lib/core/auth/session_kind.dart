/// Distinguishes a real API session from local demo development.
enum SessionKind {
  /// Authenticated via Laravel / future API. Token may be stored.
  authenticated,

  /// Local-only development session. Never treated as production auth.
  demo,
}
