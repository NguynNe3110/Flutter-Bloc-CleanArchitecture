import 'package:data/data.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _ServiceModule extends ServiceModule {}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  test('initializes the SDK once and exposes the same client through the module', () async {
    SharedPreferences.setMockInitialValues({});
    const linksChannel = MethodChannel('com.llfbandit.app_links/events');
    binding.defaultBinaryMessenger.setMockMethodCallHandler(linksChannel, (_) async => null);

    final config = SupabaseConfig(
      constants: const SupabaseConstants(
        enabled: true,
        url: 'https://example.supabase.co',
        publishableKey: 'public-test-key',
      ),
    );
    try {
      await config.init();
      final client = Supabase.instance.client;
      await config.init();
      expect(Supabase.instance.client, same(client));
      expect(client.auth.currentSession, isNull);

      if (const SupabaseConstants().enabled) {
        expect(_ServiceModule().supabaseClient, same(client));
      } else {
        expect(() => _ServiceModule().supabaseClient, throwsStateError);
      }
    } finally {
      await Supabase.instance.dispose();
      binding.defaultBinaryMessenger.setMockMethodCallHandler(linksChannel, null);
    }
  });
}
