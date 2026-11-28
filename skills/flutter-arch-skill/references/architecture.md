# Flutter feature architecture

## Ownership and file layout

| Area | Responsibility |
| --- | --- |
| `lib/features/<name>/` | A user-facing workflow, its screens, state, and operations. Extend this owner when a request changes its behavior. |
| `lib/shared/features/<name>/` | A domain capability used by multiple workflows. Keep its contracts and implementations independent of the features that consume it. |
| `lib/app/` | Startup, navigation, guards, and composition across features. A workspace or shell can own several feature providers and coordinate their interaction. |
| `lib/core/` | Application infrastructure such as DI, the configured HTTP client, API failures, pagination types, or a base use-case interface. |
| `lib/shared/widgets/`, `lib/shared/utils/` | UI components and utilities used across domain capabilities. |

Use only the layers and files needed for the task. Put business operations behind **Page → Cubit → UseCase → Repository**. DI supplies the concrete RepositoryImpl, which delegates to a DataSource and returns domain entities to the caller. A Cubit can coordinate lifecycle work through an existing domain cache contract. [Cache-first inbox example](implementation-examples.md#cache-first-inbox)

| Folder within a feature | Responsibility |
| --- | --- |
| `presentation/pages`, `presentation/widgets` | Render state and forward user actions. Use `*_page.dart` and `*_widget.dart`. |
| `presentation/cubit` | Cubit and State own feature operations, loading, results, retries, and errors. |
| `domain/use_cases` | Coordinate a feature operation through repository contracts. Match the project's existing use-case interface and parameter conventions when present. |
| `domain/entities` | Model business values and invariants using `@freezed` in `*_entity.dart` files. |
| `domain/repositories` | Express repository and cache contracts in domain types. |
| `data/repositories` | Implement the domain contract. Inject the abstract DataSource and map its response into entities or an existing domain result type. |
| `data/data_sources` | Own HTTP paths and parameters, storage operations, and access to device data. Keep the abstract DataSource and its Impl in one `*_data_source.dart` file. |
| `data/models`, `data/mappers` | Decode and encode JSON DTOs with `@JsonSerializable()` in `*_model.dart`. Map between DTOs and entities in the data layer. Extract a mapper when several operations reuse the conversion. |

## Implement an operation

1. Find the owning screen or workspace and the closest use case. Identify the repository contract and the real source of data before changing the call chain. For HTTP changes, read the available OpenAPI document, backend handler, or existing contract tests. Preserve the method, request fields, response envelope, status behavior, and pagination semantics.
2. Define the operation on the domain repository using entities and the project's existing result types. For a paginated query, the use case passes the offset or cursor to the repository. The data source issues the request through the injected HTTP client. The repository parses the envelope with the existing pagination helper and maps each DTO into an entity. Reuse a `PageResult<T>` type when available and preserve its items, availability of further pages, and optional cursor. Cubit tracks the loading, visible items, and next page. [Cursor pagination example](implementation-examples.md#message-history-from-page-to-http)
3. Reuse the app's error handling. Where a shared request wrapper converts transport exceptions to application failures, use it at the existing boundary and map feature-specific codes there. Preserve JSON key names, defaults, nullability, and the difference between fields that are omitted and fields sent as null. Validate compatibility with existing API responses and stored records when their format changes.

Presentation uses domain operations for data. Domain remains independent of Flutter widgets, HTTP clients, database drivers, and data implementations. Shared capabilities deal in domain contracts, and the app composition layer owns coordination between workflows.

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

## Verification

1. Check changed imports and concrete types against layer boundaries. For each new DataSource, confirm the contract and Impl share a file and DI binds the implementation to the contract. Keep DTO conversion in data.
2. Check that the real entry point creates or reuses the appropriate Cubit and that generated files match their annotated sources. Verify the route or workspace opens the intended screen.
3. Format the touched Dart files. Run the project's analyzer and relevant `flutter_test` tests. Use fake repository and source contracts for Cubit or widget tests and representative response or persisted-data fixtures for model tests.
4. Exercise the states affected by the task. For a paginated or cached flow, include the cached result, append or refresh, and retry where applicable. For session or real-time changes, cover stale results, reconnect, or account boundaries as relevant.
