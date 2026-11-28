# Flutter packages and project tooling

Read the target `pubspec.yaml`, lockfile, analyzer settings, generator configuration, and nearby source imports. Use the target's Flutter SDK and add dependencies required by the feature. The stack below gives each package a role within the layered architecture.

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
