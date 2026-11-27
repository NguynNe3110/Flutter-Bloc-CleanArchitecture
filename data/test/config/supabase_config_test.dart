import 'package:data/data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  test('disabled initialization does not access the Supabase SDK', () async {
    await SupabaseConfig().init();
  });

  test('invalid enabled configuration fails before SDK initialization', () async {
    await expectLater(
      SupabaseConfig(constants: const SupabaseConstants(enabled: true)).init(),
      throwsStateError,
    );
  });
}
