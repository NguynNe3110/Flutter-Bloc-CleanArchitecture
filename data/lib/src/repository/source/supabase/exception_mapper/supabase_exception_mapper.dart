import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared/shared.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseExceptionMapper extends ExceptionMapper<RemoteException> {
  @override
  RemoteException map(Object? exception) {
    if (exception is RemoteException) {
      return exception;
    }
    if (exception is TimeoutException) {
      return RemoteException(kind: RemoteExceptionKind.timeout, rootException: exception);
    }
    if (exception is SocketException ||
        exception is http.ClientException ||
        exception is FunctionsFetchException ||
        exception is AuthRetryableFetchException) {
      return RemoteException(kind: RemoteExceptionKind.network, rootException: exception);
    }
    if (exception is AuthException) {
      final expiredSession =
          exception is AuthSessionMissingException ||
          const {
            'bad_jwt',
            'invalid_jwt',
            'session_not_found',
            'refresh_token_not_found',
            'refresh_token_already_used',
          }.contains(exception.code);

      return _serverError(
        exception,
        message: exception.message,
        code: exception.code,
        statusCode: int.tryParse(exception.statusCode ?? ''),
        expiredSession: expiredSession,
      );
    }
    if (exception is PostgrestException) {
      return _serverError(
        exception,
        message: exception.message,
        code: exception.code,
        // SQLSTATE is an error identifier, not an HTTP status.
        statusCode: exception.code == 'PGRST301' ? 401 : null,
        expiredSession: exception.code == 'PGRST301',
      );
    }
    if (exception is StorageException) {
      return _serverError(
        exception,
        message: exception.message,
        code: exception.error,
        statusCode: int.tryParse(exception.statusCode ?? ''),
      );
    }
    if (exception is FunctionException) {
      return _serverError(
        exception,
        message: exception.reasonPhrase ?? 'Edge Function request failed.',
        statusCode: exception.status,
      );
    }
    if (exception is FormatException || exception is TypeError) {
      return RemoteException(kind: RemoteExceptionKind.decodeError, rootException: exception);
    }

    return RemoteException(kind: RemoteExceptionKind.unknown, rootException: exception);
  }

  RemoteException _serverError(
    Object exception, {
    required String message,
    String? code,
    int? statusCode,
    bool expiredSession = false,
  }) {
    return RemoteException(
      kind: expiredSession
          ? RemoteExceptionKind.refreshTokenFailed
          : RemoteExceptionKind.serverDefined,
      httpErrorCode: statusCode,
      serverError: ServerError(
        generalServerStatusCode: statusCode,
        generalServerErrorId: code,
        generalMessage: message,
      ),
      rootException: exception,
    );
  }
}
