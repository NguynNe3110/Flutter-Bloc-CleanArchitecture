/// Public client configuration supplied with --dart-define(-from-file).
class SupabaseConstants {
  const SupabaseConstants({
    this.enabled = const bool.fromEnvironment('SUPABASE_ENABLED'),
    this.url = const String.fromEnvironment('SUPABASE_URL'),
    this.publishableKey = const String.fromEnvironment(
      'SUPABASE_PUBLISHABLE_KEY',
      defaultValue: String.fromEnvironment('SUPABASE_ANON_KEY'),
    ),
  });

  final bool enabled;
  final String url;
  final String publishableKey;

  void validate() {
    if (!enabled) {
      return;
    }

    final uri = Uri.tryParse(url.trim());
    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      throw StateError('SUPABASE_ENABLED=true requires a valid SUPABASE_URL.');
    }
    if (publishableKey.trim().isEmpty) {
      throw StateError(
        'SUPABASE_ENABLED=true requires SUPABASE_PUBLISHABLE_KEY '
        '(or the legacy SUPABASE_ANON_KEY).',
      );
    }
  }
}
