import 'dart:async';
import 'dart:io';

import 'package:data/data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared/shared.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  final mapper = SupabaseExceptionMapper();

  test('maps transport and timeout errors', () {
    for (final error in [const SocketException('offline'), http.ClientException('offline')]) {
      expect(mapper.map(error).kind, RemoteExceptionKind.network);
    }
    expect(mapper.map(TimeoutException('slow')).kind, RemoteExceptionKind.timeout);
  });

  test('invalid login is a server error, expired sessions require login again', () {
    final invalidLogin = mapper.map(
      const AuthException('Invalid credentials', statusCode: '400', code: 'invalid_credentials'),
    );
    expect(invalidLogin.kind, RemoteExceptionKind.serverDefined);
    expect(invalidLogin.generalServerErrorId, 'invalid_credentials');
    expect(invalidLogin.httpErrorCode, 400);
    expect(mapper.map(AuthSessionMissingException()).kind, RemoteExceptionKind.refreshTokenFailed);
    expect(
      mapper.map(const PostgrestException(message: 'JWT expired', code: 'PGRST301')).kind,
      RemoteExceptionKind.refreshTokenFailed,
    );
  });

  test('preserves SQLSTATE and does not treat an RLS denial as an expired session', () {
    final denied = mapper.map(const PostgrestException(message: 'Denied', code: '42501'));
    expect(denied.kind, RemoteExceptionKind.serverDefined);
    expect(denied.generalServerErrorId, '42501');
    expect(denied.httpErrorCode, isNull);
    final duplicate = mapper.map(const PostgrestException(message: 'Duplicate', code: '23505'));
    expect(duplicate.generalServerErrorId, '23505');
  });

  test('maps Storage, Edge Functions and invalid payloads', () {
    final storage = mapper.map(const StorageException('Denied', statusCode: '403'));
    expect(storage.kind, RemoteExceptionKind.serverDefined);
    expect(storage.httpErrorCode, 403);
    expect(mapper.map(const FunctionException(status: 500)).httpErrorCode, 500);
    expect(mapper.map(const FormatException('Invalid JSON')).kind, RemoteExceptionKind.decodeError);
  });

  test('wrapper preserves application exceptions and maps SDK failures', () async {
    const original = RemoteException(kind: RemoteExceptionKind.cancellation);
    await expectLater(
      runSupabaseCatching<void>(action: () async => throw original),
      throwsA(same(original)),
    );
    await expectLater(
      runSupabaseCatching<void>(action: () async => throw TimeoutException('slow')),
      throwsA(isA<RemoteException>().having((e) => e.kind, 'kind', RemoteExceptionKind.timeout)),
    );
    expect(await runSupabaseCatching(action: () async => 42), 42);
  });
}
