import 'package:flutter_test/flutter_test.dart';
import 'package:shared/src/constants/supabase/supabase_constants.dart';

void main() {
  test('REST-only setup does not require Supabase credentials', () {
    expect(() => const SupabaseConstants().validate(), returnsNormally);
  });

  test('enabled setup rejects missing or invalid configuration', () {
    for (final url in ['', 'not-a-url', 'ftp://example.com', 'https:///']) {
      expect(
        () => SupabaseConstants(enabled: true, url: url, publishableKey: 'public-key').validate(),
        throwsStateError,
      );
    }
    expect(
      () => const SupabaseConstants(enabled: true, url: 'https://example.supabase.co').validate(),
      throwsStateError,
    );
  });

  test('accepts hosted and local Supabase URLs', () {
    for (final url in ['https://example.supabase.co', 'http://127.0.0.1:54321']) {
      expect(
        () => SupabaseConstants(enabled: true, url: url, publishableKey: 'public-key').validate(),
        returnsNormally,
      );
    }
  });
}
