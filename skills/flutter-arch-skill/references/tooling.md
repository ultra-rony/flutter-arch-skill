# Flutter packages and project tooling

Read the target `pubspec.yaml`, lockfile, analyzer settings, generator configuration, and nearby source imports. Use the target's Flutter SDK and add dependencies required by the feature. See the full [package inventory](#package-inventory) for roles and example version constraints.

## Package roles

| Concern | Packages and integration |
| --- | --- |
| Cubit and rendering | `flutter_bloc` provides Cubit, scoped providers, builders, and listeners. `flutter_test` provides widget tests and fakes. |
| Immutable entities and state | `freezed_annotation` supplies the annotations. `freezed` belongs in `dev_dependencies` and generates the immutable entities and state types. Match field-based or sealed state to the workflow. |
| JSON DTOs | `json_annotation` supplies `@JsonSerializable` and `@JsonKey`. `json_serializable` belongs in `dev_dependencies`. Use response-only decoding or bidirectional serialization as the contract requires. |
| Dependency injection | `get_it` and `injectable` provide the container and bindings. `injectable_generator` generates the setup. Use the app's existing `@InjectableInit()` entry point and any `@module` that configures services. |
| Navigation | `auto_route` provides typed routes and guards when the app uses it. `auto_route_generator` generates the route classes from the annotated screens and router. |
| Build orchestration | `build_runner` runs generators from the target package root. Read the project's existing build command for its options. |
| Networking | `dio` supplies HTTP through the app's configured client, interceptors, and failure handling. `web_socket_channel` belongs behind an existing shared real-time transport when the feature consumes live events. |
| Local data | `shared_preferences` handles lightweight preferences, `flutter_secure_storage` handles protected values, and `sqflite` handles structured caches. Reuse the database factory chosen by the app, including `sqflite_common_ffi_web` for web or `sqflite_common_ffi` in host-side tests where configured. |
| UI | Use the app's Material or Cupertino imports. This stack can use `material_ui` and `cupertino_ui` for components and `package:flutter/widgets.dart` for foundational widgets. |
| Platform integrations | Follow the existing adapters for feature-specific packages such as `image_picker`, `camera`, `record`, `video_player`, `flutter_webrtc`, `flutter_contacts`, and `phone_numbers_parser`. |
| Feature scaffolding | `mason_cli` runs the project's brick. Its configuration lives in `mason.yaml`, the brick directory, and any Makefile targets. |

Dio, real-time messaging, SQLite, and native integrations are feature-dependent. Use the project's existing clients, stores, and package versions for those paths.

## Feature templates

For a new workflow, start from the generator documented by the target project. Inspect `mason.yaml`, the `Makefile`, and the configured brick before running it. If the project exposes a brick named `feature` and these Make targets, the workflow is to fetch the brick when needed and generate the feature by its snake_case name.

```sh
make get_mason
make new_feature name=order_history
```

When the project invokes the brick directly, use its documented `mason get` and `mason make` arguments. A layered feature brick commonly creates these six source files under `lib/features/<name>/`.

| Location | Complete it with |
| --- | --- |
| `presentation/pages/<name>_page.dart` | Screen rendering, user actions, and the existing navigation entry point. |
| `presentation/cubit/<name>_cubit.dart` and `<name>_state.dart` | Actual state transitions, dependencies, and the lifetime selected for the screen or workspace. |
| `domain/repositories/<name>_repository.dart` | The repository contract for new data operations. |
| `data/repositories/<name>_repository_impl.dart` | Domain mapping and calls to the injected data-source abstraction. |
| `data/data_sources/<name>_remote_data_source.dart` | The source contract and implementation using the configured network client. |

Read the generated files. Replace the page placeholder, use factory-scoped DI for an owned Cubit even when the brick starts it as a singleton, and keep package imports aligned with the target `pubspec.yaml`. If the operation already belongs to a shared repository, reuse that contract and remove any unused stubs created by this scaffold. Add use cases, entities, DTOs, or mappers as required by the feature.

### Bundled scaffold

For a new screen without a project feature template, use [scaffold.dart](../scripts/scaffold.dart). Set `SKILL_DIR` to the absolute directory containing the loaded `SKILL.md` and run the script from the Flutter package root. The target app needs `flutter_bloc` for the generated Cubit and Page. Add it with `flutter pub add flutter_bloc` when it is missing.

```sh
dart "$SKILL_DIR/scripts/scaffold.dart" order_history
```

Append `--injectable` when the project already uses Injectable. The helper creates a Page, Cubit, and State under the feature's `presentation/` directory. Supply the Cubit factory at the app entry point and adapt the initial state to the feature's actual behavior.

## Code generation

From the target package root, run the configured generation command whenever changing annotated entities, DTOs, state, DI bindings, or typed routes. A Build Runner project commonly runs this command.

```sh
dart run build_runner build
```

- For Freezed, declare the appropriate `part '<library>.freezed.dart';` in the owning Dart library. When the State file is a `part of` the Cubit library, the generated Freezed part belongs to that Cubit library.
- For JsonSerializable, keep the model's `part '<library>.g.dart';` and the generated factory or serializer calls consistent with the DTO annotations. Apply wire naming conventions with `@JsonKey` or the model's field rename setting.
- For DI, adjust the injectable class or module and regenerate the container configuration. Review missing-registration warnings and resolve the changed contract or factory from the initialized container in a focused test when DI wiring changes. Initialize the test platform bindings and any required preference or database fakes first.
- For a new AutoRoute entry, annotate the Page, generate the route class, add it to the router with the existing guards and naming conventions, then regenerate.

Edit annotated source files and configuration so generators can produce the corresponding `*.freezed.dart`, `*.g.dart`, `*.gr.dart`, and DI configuration. Keep generated files according to the target repository's conventions.

## Package inventory

The tables list packages and example constraints for a Flutter app with layered features, networking, and optional platform integrations. Keep the target app's own Dart and dependency constraints. Inspect `pubspec.lock` or run `flutter pub deps --style=compact` from the target package to see the resolved versions and transitive dependencies.

### Runtime dependencies

| Package | Example constraint | Role |
| --- | --- | --- |
| `flutter` | Flutter SDK | App startup, platform bindings, and core widgets. |
| `cupertino_icons` | `^2.0.0` | Cupertino icon font. |
| `cupertino_ui` | `^1.1.7` | iOS-style controls and navigation UI. |
| `material_ui` | `^1.11.1` | Material components, themes, and layouts. |
| `dio` | `^5.9.2` | Configured HTTP client, interceptor, and file upload or download. |
| `get_it` | `^9.2.1` | Container for dependency lookups at app and feature entry points. |
| `flutter_bloc` | `^9.1.1` | Cubits, providers, builders, listeners, and observer. |
| `cached_network_image` | `^4.0.7` | Cached remote image rendering. |
| `logger` | `^2.7.0` | Application, HTTP, Cubit, and cache diagnostics. |
| `freezed_annotation` | `^3.1.0` | Annotations for immutable entities and state. |
| `shared_preferences` | `^2.5.5` | Lightweight preferences such as appearance settings. |
| `flutter_secure_storage` | `^11.2.0` | Storage for session credentials. |
| `json_annotation` | `^4.12.0` | Annotations for JSON models and their field names. |
| `injectable` | `^3.0.0` | Factory and singleton registrations, module bindings, and generator entry point. |
| `url_launcher` | `^6.3.2` | Opens phone links and external URLs. |
| `auto_route` | `^11.2.0` | Typed routes and session guards. |
| `google_fonts` | `^9.0.0` | Google Fonts loading. |
| `device_info_plus` | `^13.1.0` | Device and OS information. |
| `image_picker` | `^1.2.2` | Image capture through the platform picker. |
| `camera` | `^0.12.2` | Camera preview and in-app video recording. |
| `intl` | `^0.20.3` | Locale-aware formatting. |
| `path_provider` | `^2.1.6` | Temporary files for native video previews. |
| `path` | `^1.9.1` | Joins native cache and media paths. |
| `sqflite` | `^2.4.3` | SQLite for the profile and cache on native targets, and shared database types. |
| `file_picker` | `^13.4.1` | Attachment selection and saving. |
| `mime` | `^2.1.0` | Media content-type detection. |
| `uuid` | `^4.6.0` | Client-generated identifiers for outgoing messages and calls. |
| `web_socket_channel` | `^3.0.3` | Shared real-time transport for chat and calls. |
| `sqflite_common_ffi_web` | `^1.2.2` | Web SQLite factory with the worker and WASM assets supplied by the app. |
| `flutter_webrtc` | `^1.6.3` | Call media, peer connection, and audio output. |
| `video_player` | `^2.14.0` | Video attachments and previews. |
| `pointer_interceptor` | `^0.10.1+3` | Pointer handling for controls above browser media. |
| `web` | `^1.1.1` | Browser APIs for video files, previews, and audio playback behind web adapters. |
| `record` | `^7.2.0` | Microphone capture for voice messages. |
| `flutter_contacts` | `^2.6.0` | Device contact permission and lookup. |
| `phone_numbers_parser` | `^9.2.0` | Parsing and normalizing contact phone numbers. |

### Development dependencies

| Package | Example constraint | Role |
| --- | --- | --- |
| `flutter_test` | Flutter SDK | Widget, Cubit, model, and storage tests. |
| `flutter_lints` | `^6.0.0` | Lint rules included by `analysis_options.yaml`. |
| `build_runner` | `^2.15.0` | Runs the configured Dart generators. |
| `injectable_generator` | `^3.1.0` | Generates the GetIt registration setup. |
| `auto_route_generator` | `^10.6.0` | Generates typed route classes. |
| `json_serializable` | `^6.14.0` | Generates JSON serializers and deserializers. |
| `freezed` | `^4.0.0-dev.3` | Generates immutable entities and Cubit state types. |
| `sqflite_common_ffi` | `^2.4.7` | Provides the SQLite factory for host-side tests. |

### External feature tooling

For a project using Mason, install `mason_cli` with `dart pub global activate mason_cli` and expose the Dart pub cache's `bin` directory on `PATH`. Use the target project's `mason.yaml` to find the feature brick and its `brick.yaml` to check Mason compatibility. Use the [feature template workflow](#feature-templates) when the app provides the corresponding Make targets.
