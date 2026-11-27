import 'package:data/data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _MockClient extends Mock implements SupabaseClient {}

class _MockAuth extends Mock implements GoTrueClient {}

void main() {
  late _MockClient client;
  late _MockAuth auth;
  late SupabaseAuthService service;

  setUp(() {
    client = _MockClient();
    auth = _MockAuth();
    when(() => client.auth).thenReturn(auth);
    service = SupabaseAuthService(client);
  });

  test('maps a rejected login through the shared exception model', () async {
    when(
      () => auth.signInWithPassword(email: 'user@example.com', password: 'wrong'),
    ).thenThrow(const AuthException('Invalid credentials', code: 'invalid_credentials'));

    await expectLater(
      service.signIn(email: 'user@example.com', password: 'wrong'),
      throwsA(
        isA<RemoteException>().having(
          (error) => error.generalServerErrorId,
          'server error identifier',
          'invalid_credentials',
        ),
      ),
    );
  });

  test('returns the SDK auth result and lets the SDK own session state', () async {
    final response = AuthResponse();
    when(
      () => auth.signInWithPassword(email: 'user@example.com', password: 'password'),
    ).thenAnswer((_) async => response);
    expect(await service.signIn(email: 'user@example.com', password: 'password'), same(response));
    verify(
      () => auth.signInWithPassword(email: 'user@example.com', password: 'password'),
    ).called(1);
  });
}
