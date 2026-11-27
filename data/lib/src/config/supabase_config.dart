import 'package:shared/shared.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig extends Config {
  SupabaseConfig({this.constants = const SupabaseConstants()});

  final SupabaseConstants constants;

  @override
  Future<void> config() async {
    constants.validate();
    if (!constants.enabled) {
      return;
    }

    await Supabase.initialize(
      url: constants.url.trim(),
      publishableKey: constants.publishableKey.trim(),
      // Error reporting goes through the application's exception handler.
      debug: false,
    );
  }
}
