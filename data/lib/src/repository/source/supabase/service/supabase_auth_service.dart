import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../helper/run_supabase_catching.dart';

/// Use from a repository implementation; SDK types stay in the data layer.
@lazySingleton
class SupabaseAuthService {
  SupabaseAuthService(this._client);

  final SupabaseClient _client;

  User? get currentUser => _client.auth.currentUser;

  Session? get currentSession => _client.auth.currentSession;

  /// Consumers must handle stream errors and cancel their subscriptions.
  Stream<AuthState> get onAuthStateChange => _client.auth.onAuthStateChange;

  Future<AuthResponse> signIn({required String email, required String password}) {
    return runSupabaseCatching(
      action: () => _client.auth.signInWithPassword(email: email, password: password),
    );
  }

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? emailRedirectTo,
  }) {
    return runSupabaseCatching(
      action: () =>
          _client.auth.signUp(email: email, password: password, emailRedirectTo: emailRedirectTo),
    );
  }

  Future<void> signOut() {
    return runSupabaseCatching(action: () => _client.auth.signOut());
  }

  Future<void> resetPassword({required String email, String? redirectTo}) {
    return runSupabaseCatching(
      action: () => _client.auth.resetPasswordForEmail(email, redirectTo: redirectTo),
    );
  }
}
