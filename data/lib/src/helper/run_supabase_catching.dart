import 'package:shared/shared.dart';

import '../repository/source/supabase/exception_mapper/supabase_exception_mapper.dart';

/// Keeps Supabase SDK exceptions inside the data layer.
Future<T> runSupabaseCatching<T>({required Future<T> Function() action}) async {
  try {
    return await action();
  } on AppException {
    rethrow;
  } catch (error, stackTrace) {
    Error.throwWithStackTrace(SupabaseExceptionMapper().map(error), stackTrace);
  }
}
