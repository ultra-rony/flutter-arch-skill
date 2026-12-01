# Flutter feature architecture

## Ownership and file layout

Feature-first Clean Architecture groups code by workflow. Each feature directory contains the `presentation/`, `domain/`, and `data/` layers its workflow needs. Use the target project's existing paths. For a project without an established layout, use the following structure and create the directories the task needs.

```text
lib/
├── main.dart               Flutter entry point
├── app/                    App root and composition across features
│   ├── router/             Route definitions and guards
│   └── navigation/         App shell, tabs, and workspaces
├── core/                   Application infrastructure and base abstractions
│   ├── di/                 Dependency registration and configured clients
│   ├── network/            HTTP, realtime transport, errors, and pagination
│   └── use_cases/          Base use-case contracts
├── shared/
│   ├── utils/              Shared helpers, formatters, and validators
│   │   └── constants.dart  App-wide constants and configuration defaults
│   ├── features/<name>/    Capabilities used by multiple workflows
│   ├── widgets/            UI components reused across features
│   └── theme/              App themes and appearance settings
└── features/<name>/        User-facing workflow, screens, state, and operations
```

Put base contracts such as `UseCase` in `lib/core/use_cases/`. Put concrete use cases in `domain/use_cases/` inside the feature or shared capability that owns the operation. Keep shared capabilities independent of the features that consume them. A workspace or shell in `lib/app/navigation/` can own several feature providers and coordinate their interaction.

Put business operations behind **Page → Cubit → UseCase → Repository**. DI supplies the concrete RepositoryImpl, which delegates to a DataSource and returns domain entities to the caller. A Cubit can coordinate lifecycle work through an existing domain cache contract. [Cache-first inbox example](implementation-examples.md#cache-first-inbox)

| Folder within a feature | Responsibility |
| --- | --- |
| `presentation/pages` | Compose the screen from widgets, connect it to its Cubit, and handle screen-level UI effects. Use `*_page.dart`. |
| `presentation/cubit` | Cubit and State own feature operations, loading, results, retries, and errors. |
| `presentation/widgets` | Implement feature-specific UI components such as list rows, forms, and empty or error views. Use `*_widget.dart`. |
| `domain/use_cases` | Coordinate a feature operation through repository contracts. Match the project's existing use-case interface and parameter conventions when present. |
| `domain/entities` | Model business values and invariants using `@freezed` from `freezed_annotation` in `*_entity.dart` files. |
| `domain/repositories` | Express repository and cache contracts in domain types. |
| `data/repositories` | Implement the domain contract. Inject the abstract DataSource and map its response into entities or an existing domain result type. |
| `data/data_sources` | Own HTTP paths and parameters, storage operations, and access to device data. Keep the abstract DataSource and its Impl in one `*_data_source.dart` file. |
| `data/models` | Decode and encode JSON DTOs with `@JsonSerializable()` from `json_annotation` in `*_model.dart` files. |
| `data/mappers` | Map between DTOs and entities in the data layer. Extract a mapper when several operations reuse the conversion. |

Follow the target project's mapper conventions. For new mappings without an established convention, use `toEntity()` to convert a data model to a domain entity and `toModel()` to convert a domain entity to a data model. Implement the directions the feature needs. [Message mapping example](implementation-examples.md#message-history-from-page-to-http)

## Implement an operation

1. Find the owning screen or workspace and the closest use case. Identify the repository contract and the real source of data before changing the call chain. For HTTP changes, read the available OpenAPI document, backend handler, or existing contract tests. Preserve the method, request fields, response envelope, status behavior, and pagination semantics.
2. Define the operation on the domain repository using entities and the project's existing result types. For a paginated query, the use case passes the offset or cursor to the repository. The data source issues the request through the injected HTTP client. The repository parses the envelope with the existing pagination helper and maps each DTO into an entity. Reuse a `PageResult<T>` type when available and preserve its items, availability of further pages, and optional cursor. Cubit tracks the loading, visible items, and next page. [Cursor pagination example](implementation-examples.md#message-history-from-page-to-http)
3. Reuse the app's error handling. Where a shared request wrapper converts transport exceptions to application failures, use it at the existing boundary and map feature-specific codes there. Preserve JSON key names, defaults, nullability, and the difference between fields that are omitted and fields sent as null. Validate compatibility with existing API responses and stored records when their format changes.

Presentation uses domain operations for data. Domain remains independent of Flutter widgets, HTTP clients, database drivers, and data implementations. Shared capabilities deal in domain contracts, and the app composition layer owns coordination between workflows.

## Feature widgets

Keep feature-specific components under `presentation/widgets/`. Reuse the target project's UI components, theme, and localization. Use `lib/shared/widgets/` for UI components used across features that can accept all their input from the caller.

When a page already reads the Cubit state, pass the values the widget renders and callbacks for user actions through its constructor. The page wires those actions to the existing Cubit, which runs the feature operations. [Message history widget example](implementation-examples.md#message-history-widget)

## State and lifecycle

- Use `BlocBuilder` for rendering state and `BlocListener` for one-time effects such as navigation or messages. Use `BlocConsumer` when both belong in the same subtree. Start the initial operation where the feature's inputs and owner are available.
- Match nearby state patterns. A Freezed state can model field-based state with defaults or distinct variants for workflow stages. When the state is a `part of` the Cubit library, keep both the state and generated Freezed parts there and import the Cubit library from consumers.
- For refresh and pagination, preserve useful visible data, track retry separately where needed, and merge pages using stable IDs. Guard against late responses after disposal or after the active query or account changes. Cancel timers and subscriptions with the owner that created them.
- For cache-backed flows, use the shared cache contract and existing identity scope. Define what is visible during refresh and what happens on reconnect. Cover migration, reopening, or account isolation when the change affects persisted data.

## DI and navigation

- Register reusable repositories and new data sources by contract. With Injectable, use `@LazySingleton(as: Contract)` and inject the abstraction into callers. Use the DI module for configured clients, platform-specific factories, or an implementation that serves multiple interfaces. Preserve existing bindings when extending a feature unless the requested change needs a different boundary.
- Register an owned Cubit with `@injectable` and instantiate it with `BlocProvider(create: (_) => getIt<FeatureCubit>())`. The provider closes the instance. Pass an existing app-scoped instance with `BlocProvider.value` and keep disposal with its original owner. Use the screen or workspace lifetime to decide the binding.
- Put cross-feature interactions in the app shell or workspace that owns them. A screen hosted in a tab, dialog, or workspace can use that entry point. For a separately addressable screen, register it with the app router and use existing guards and route conventions.
- In AutoRoute projects, add `@RoutePage()` for a new typed route, run generation to obtain the route class, register it in the router, and regenerate. See the [tooling reference](tooling.md#code-generation) for the generation workflow.

## Unit tests

Before placing a test, read the target project's test instructions and look for nearby tests for the same feature and layer. Match the project's existing test root, directory layout, and file naming exactly. Extend the existing test file for the source when one is present.

When there is no established layout, mirror the full path relative to `lib/` under `test/` in the same package and replace `.dart` with `_test.dart`.

| Source | Unit test in a mirrored layout |
| --- | --- |
| `lib/features/message_thread/presentation/cubit/message_thread_cubit.dart` | `test/features/message_thread/presentation/cubit/message_thread_cubit_test.dart` |
| `lib/shared/features/messaging/data/repositories/message_repository_impl.dart` | `test/shared/features/messaging/data/repositories/message_repository_impl_test.dart` |

Test the behavior owned by the layer. Assert the relevant state sequence for a Cubit, the result or failure for a use case, and mapping or error handling for a repository. Reuse the project's test helpers, fixtures, and doubles. Inject a fake or mock at the existing dependency boundary to isolate network, storage, or platform calls. Run the affected tests with the project's usual command, such as `flutter test <test-file>` from the owning Flutter package.

## Verification

1. Check changed imports and concrete types against layer boundaries. For each new DataSource, confirm the contract and Impl share a file and DI binds the implementation to the contract. Keep DTO conversion in data.
2. Check that the real entry point creates or reuses the appropriate Cubit and that generated files match their annotated sources. Verify the route or workspace opens the intended screen.
3. Format the touched Dart files. Run the project's analyzer and relevant tests. Use fakes at the project's dependency boundaries for widget tests and representative response or persisted-data fixtures for model tests.
4. Exercise the states affected by the task. For a paginated or cached flow, include the cached result, append or refresh, and retry where applicable. For session or real-time changes, cover stale results, reconnect, or account boundaries as relevant.
