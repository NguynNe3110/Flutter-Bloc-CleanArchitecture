# Supabase setup

Supabase is an optional data source alongside REST and GraphQL. The Firebase
initialization hook in `app/lib/main.dart` remains available for projects that
configure Firebase themselves.

## Enable per flavor

Run `./tools/setup.ps1` from the repository root on Windows. It creates
`env/develop.env`, `env/qa.env`, `env/staging.env` and `env/production.env` from
`.env.example` without overwriting existing files. On macOS/Linux, use
`make gen_env` followed by `make sync`.

Edit the appropriate file:

```dotenv
FLAVOR=develop
SUPABASE_ENABLED=true
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_PUBLISHABLE_KEY=your-public-client-key
```

Use the Project URL and publishable key from the Supabase dashboard. The legacy
`SUPABASE_ANON_KEY` is also accepted when `SUPABASE_PUBLISHABLE_KEY` is absent.
Never put a secret or `service_role` key in a Flutter app. Dart defines are
compiled into the client, so use Row Level Security (RLS) and Storage policies
to control access. Local environment files are ignored by Git.

Run from `app/`:

```sh
flutter run --flavor develop --dart-define-from-file=../env/develop.env
```

Android Studio can use the shared **Debug Develop** configuration under `.run/`.
In VS Code, run `make gen_env` to refresh the existing launch configurations,
or add `--dart-define-from-file=../env/develop.env` to the app launch arguments.
Fully stop and restart the app after changing defines.

`SUPABASE_ENABLED` defaults to `false`. With this value the app starts without
Supabase credentials. When enabled, invalid or missing configuration fails at
startup with an explicit configuration error.

## Initialization and dependency injection

`AppInitializer` initializes the shared module, then `DataConfig`, then domain
and app modules. `DataConfig` awaits `SupabaseConfig` before awaiting the data DI
graph (including preferences and ObjectBox). Injectable exposes one lazy
`SupabaseClient` backed by `Supabase.instance.client`.

Inject the client into data services; keep SDK models out of domain and UI:

```dart
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../helper/run_supabase_catching.dart';

@lazySingleton
class ProfileSupabaseService {
  ProfileSupabaseService(this._client);

  final SupabaseClient _client;

  Future<Map<String, dynamic>?> getProfile(String id) {
    return runSupabaseCatching(
      action: () => _client.from('profiles').select().eq('id', id).maybeSingle(),
    );
  }
}
```

The example assumes a `profiles` table and RLS policies that you create for your
own product. Map its response to a domain entity in your repository, following
the existing data mapper conventions. Regenerate data DI after adding services:

```sh
dart run melos run force_build_data
```

Enabling Supabase initializes the SDK and makes these services available. The
sample `RepositoryImpl` continues using REST; select the appropriate services
in your repository when implementing a Supabase feature. You can use multiple
backends within one app.

## Authentication

`SupabaseAuthService` provides `signIn`, `signUp`, `signOut`, `resetPassword`,
`currentUser`, `currentSession` and `onAuthStateChange`. Inject it into the data
repository and map its SDK responses to your domain models. Supabase user IDs
are UUID strings; the existing demo REST `User.id` is an integer, so model a
Supabase identity explicitly instead of converting a UUID to an integer.

Do not copy Supabase tokens into REST preferences or attach REST's refresh-token
interceptor to Supabase. The SDK handles its own persisted session and refresh.
Use Supabase session state for Supabase login checks. With email confirmation
enabled, `signUp` can return a user without an active session.

For OAuth, magic links, email confirmation or password recovery, configure your
app's redirect URL in Supabase **Authentication > URL Configuration** and the
matching Android intent filter / iOS URL scheme. Pass that URL through
`emailRedirectTo` or `redirectTo`. The base intentionally leaves these
product-specific URLs unset. Supabase's Flutter integration handles incoming
auth links; turn off Flutter's own deep-link handler when following Supabase's
deep-link setup, and check your existing router links. Plain email/password
sign-in needs no redirect configuration.

Handle `onAuthStateChange` stream errors explicitly and cancel subscriptions
when their owner is disposed. Handle password recovery events in your app's
navigation flow.

## Database, Storage, Realtime and Edge Functions

Use the injected client for `.from(...)`, `.storage`, `.channel(...)` and
`.functions.invoke(...)`. Wrap asynchronous requests in `runSupabaseCatching`.
It maps auth, PostgREST, Storage, function, network and timeout errors into the
base's `RemoteException`, preserving application exceptions and stack traces.
An invalid login remains a server-defined error; expired JWT/session errors
map to `refreshTokenFailed`. RLS denials retain their SQLSTATE identifiers.

The wrapper handles futures. For Realtime streams, handle errors in the stream
subscription and map them with `SupabaseExceptionMapper` as appropriate. Remove
Realtime channels when their owner is disposed.

No application-specific tables, buckets or policies are installed by this base.

## Compatibility notes

- Supabase Flutter is pinned to `2.17.2`, matching the reference project.
- Artemis required `http 0.13`, which conflicts with Supabase's `http 1.x`.
  GraphQL generation now uses `graphql_codegen`; inputs live in
  `data/lib/src/repository/source/api/graphql/`. Generated Dart types have the
  `graphql_codegen` naming convention; the demo does not consume the old types.
- Current Flutter test dependencies require a newer analyzer. Freezed 3,
  injectable, routing and ObjectBox generators were updated together; Freezed
  models are declared abstract and the router extends `RootStackRouter`.
- `encrypted_shared_preferences` conflicted with the updated ObjectBox
  generator's cryptography dependency. REST tokens now use
  `flutter_secure_storage`. Existing apps adopting this base must sign in again
  or implement a separate migration for previously encrypted tokens. Supabase
  session storage remains managed by its SDK.

Injectable can report unregistered dependencies that belong to other modules
during generation. `AppInitializer` registers those modules in order at runtime.

Code generation uses `--force-jit` because FlutterGen reads the isolate package
configuration. Its current settings use `line_length`; legacy `line_lenght` and
`null_safety` keys are not supported.

## References

- [Supabase Flutter quickstart](https://supabase.com/docs/guides/getting-started/quickstarts/flutter)
- [Supabase initialization](https://supabase.com/docs/reference/dart/initializing)
- [Supabase Flutter auth deep links](https://supabase.com/docs/guides/auth/native-mobile-deep-linking)
- [GraphQL code generation](https://pub.dev/packages/graphql_codegen)
