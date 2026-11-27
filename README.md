# Tutorials for this project

* English: https://medium.com/@NALSengineering/list/building-a-perfect-boilerplate-flutter-project-from-scratch-3c2b29d9dfa8

* Vietnamese: https://medium.com/@NALSengineering/list/flutter-xay-dung-base-project-hoan-hao-tu-a-en-a-c240f845f660

* Code-generation tool: https://github.com/ntminhdn/Flutter-Bloc-CleanArchitecture/blob/master/tools/nals/nalsmobilebrain-0.10.0.vsix

* Tool's features: https://medium.com/@NALSengineering/a-must-have-tool-if-youre-working-with-clean-architecture-4cfd07b473b6

* How to build the tool: https://medium.com/@NALSengineering/code-2x-faster-with-custom-vscode-extensions-4f68e362be3d

# Flutter Bloc - Clean Architecture

Flutter project using clean architecture and bloc pattern.

![Architecture](images/project_architecture.png?raw=true)

## Features

1. Architecture: Clean Architecture
1. State management: [flutter_bloc](https://pub.dev/packages/flutter_bloc)
1. Navigation: [auto_route](https://pub.dev/packages/auto_route)
1. DI: [get_it](https://pub.dev/packages/get_it), [injectable](https://pub.dev/packages/injectable)
1. REST API: [dio](https://pub.dev/packages/dio)
1. Supabase: optional Auth, Database, Storage, Realtime and Edge Functions; see [setup guide](docs/SUPABASE.md).
1. GraphQL: [graphql_codegen](https://pub.dev/packages/graphql_codegen), [graphql_flutter](https://pub.dev/packages/graphql_flutter)
1. Database: [objectbox](https://pub.dev/packages/objectbox)
1. Preferences: shared_preferences; REST token storage: flutter_secure_storage
1. Data class: [freezed](https://pub.dev/packages/freezed)
1. Lint: [dart_code_metrics](https://pub.dev/packages/dart_code_metrics), [flutter_lints](https://pub.dev/packages/flutter_lints)
1. CI/CD: Github Actions, Bitbucket Pipelines
1. Unit Test: [mocktail](https://pub.dev/packages/mocktail), [bloc_test](https://pub.dev/packages/bloc_test)
1. Paging: [infinite_scroll_pagination](https://pub.dev/packages/infinite_scroll_pagination)
1. Utils: [rxdart](https://pub.dev/packages/rxdart), [dartx](https://pub.dev/packages/dartx), [async](https://pub.dev/packages/async)
1. Assets generator: [flutter_gen_runner](https://pub.dev/packages/flutter_gen_runner), [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons), [flutter_native_splash](https://pub.dev/packages/flutter_native_splash)


16. Shimmer loading effect

https://user-images.githubusercontent.com/22645452/204953475-65522ee8-caaf-4fa4-9305-507c390914f3.mp4

17. Load more

https://user-images.githubusercontent.com/22645452/204954223-1e5e8731-2baa-45d3-bf04-d26e09600975.mp4

18. Retry when error

https://user-images.githubusercontent.com/22645452/204954446-db337cad-d509-47d4-984c-d54f0386afb4.mp4

19. Nested navigation

https://user-images.githubusercontent.com/22645452/204954558-ceddfea2-bce0-472d-b02a-6066212a8758.mp4

20. Dark mode

https://user-images.githubusercontent.com/22645452/204954605-fe57620c-69af-4628-bdc6-8483c8f3f4a9.mp4

21. Change App Language

https://user-images.githubusercontent.com/22645452/204954653-a704d380-0f6a-419d-a740-3bff74252ce2.mp4


## Getting Started

### Requirements

- Flutter **3.44.1** / Dart **3.12.1** (the checked toolchain).
- Melos **6.3.3**, pinned in the root pubspec; use `dart run melos`.
- Android: JDK **21**, Gradle **9.8.0**, AGP **9.0.1**, Kotlin **2.3.20**,
  compile/target SDK **36**. Install Android SDK Platform 36 through SDK Manager.
- iOS builds require macOS, Xcode and CocoaPods compatible with your Flutter SDK.

### Windows setup (PowerShell)

Install Flutter, Android SDK and JDK 21. Set `JAVA_HOME` to your JDK 21 folder
and add its `bin` directory to `PATH`. Check `java -version` and `flutter doctor -v`.
In Android Studio, choose **Settings > Build, Execution, Deployment > Build Tools
> Gradle > Gradle JDK** and select JDK 21. If Flutter selects another Java version,
run `flutter config --jdk-dir="C:\path\to\jdk-21"` (this changes the local Flutter
configuration). JDK 21 is the toolchain used to validate this base.

Gradle and the Android Gradle Plugin (AGP) have separate version numbers.
Gradle 9.8.0 requires upgrading this base's old AGP 8.13.2 because that plugin
uses Gradle internal APIs removed in Gradle 9.6. The base uses AGP 9.0.1 with
`android.builtInKotlin=false` and `android.newDsl=false`, the compatibility
settings required by Flutter 3.44 and the current Android plugins. Keep these
settings until Flutter and all plugins have migrated to built-in Kotlin and
the new Android DSL. See the [Flutter migration guide](https://docs.flutter.dev/release/breaking-changes/migrate-to-built-in-kotlin)
and [Gradle compatibility matrix](https://docs.gradle.org/9.8.0/userguide/compatibility.html).
`flutter_udid` is pinned to 4.1.6 to remove its old `jcenter()` repository setup
while retaining compatibility with the legacy Kotlin bridge.

From the repository root:

```powershell
./tools/setup.ps1
cd app
flutter run --flavor develop --dart-define-from-file=../env/develop.env
```

The setup script creates missing flavor environment files, installs dependencies,
generates localization, then generates shared, domain, data and app code in order.
It leaves existing environment files intact. Use `-SkipCodegen` only when generated
files are already available. No global Melos installation or GNU Make is required.

Open the repository root in Android Studio and select **Debug Develop** (shared
configuration in `.run/Debug_Develop.run.xml`). Its Android build flavor and Dart
`FLAVOR` value both use `develop`.

### macOS/Linux setup

```sh
flutter pub get
dart pub global activate melos 6.3.3
make gen_env
make sync
cd app
flutter run --flavor develop --dart-define-from-file=../env/develop.env
```

`make sync` runs localization and code generation in dependency order. Lefthook
is optional. The `tools/gen_env` utility can refresh the existing local IDE
configurations after editing environment files.

### Choose a data source

REST and GraphQL remain available. Firebase initialization is a hook in
`app/lib/main.dart`; configure Firebase for your own app if needed. Supabase is
optional and disabled by default. To enable it, set `SUPABASE_ENABLED=true`,
`SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` in your flavor's environment file.
See [Supabase setup and repository integration](docs/SUPABASE.md).

### Generated files and dependency versions

Generated localization, Freezed models, injectable DI, routes and ObjectBox code
are intentionally ignored by Git. Run the setup script or `make sync` after a
fresh clone. ObjectBox's model JSON is tracked to retain stable entity/property
IDs. Commit `app/pubspec.lock` and the root `pubspec.lock` when dependencies
change; these preserve the app and Melos versions used during verification.

On Windows, `kotlin.incremental=false` in `app/android/gradle.properties` avoids
Kotlin incremental-cache failures when the repository and Pub cache are on
different drives. You may remove the workaround when both paths use one drive.

Validation commands from the repository root:

```sh
dart run melos exec --flutter -- "flutter analyze --no-pub --no-fatal-infos"
dart run melos run test
```

The demo still emits deprecation infos for some UI and URL-launching APIs; the
analysis command above keeps those infos nonfatal. Run `dart analyze` inside
`nals_lints/` to check the custom lint package separately.

## Upgrade Flutter
- Update Flutter version in:
    - [README.md](#requirements)
    - [bitbucket-pipelines.yml](bitbucket-pipelines.yml)
    - [ci.yaml](.github/workflows/ci.yaml)
    - [cd_develop.yaml](.github/workflows/cd_develop.yaml)
    - [cd_qa.yaml](.github/workflows/cd_qa.yaml)
    - [cd_staging.yaml](.github/workflows/cd_staging.yaml)
    - [cd_production.yaml](.github/workflows/cd_production.yaml)

## Upgrade Melos
- Update Melos version in:
    - [README.md](#requirements)
    - [Install](#install)
    - [bitbucket-pipelines.yml](bitbucket-pipelines.yml)
    - [ci.yaml](.github/workflows/ci.yaml)
    - [cd_develop.yaml](.github/workflows/cd_develop.yaml)
    - [cd_qa.yaml](.github/workflows/cd_qa.yaml)
    - [cd_staging.yaml](.github/workflows/cd_staging.yaml)
    - [cd_production.yaml](.github/workflows/cd_production.yaml)

## License

MIT
