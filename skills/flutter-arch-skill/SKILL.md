---
name: flutter-arch-skill
description: Build, extend, and review Flutter features end to end with feature-first Clean Architecture. Use for feature ownership, Mason scaffolding, the Page, Cubit, UseCase, Repository and DataSource flow, Injectable DI, AutoRoute wiring, Freezed or JSON model changes, and verification through analysis and tests.
license: MIT
---

# Flutter Arch Skill

Work in the target Flutter package with `pubspec.yaml` and `lib/`. Read the project's applicable instructions, including `AGENTS.md` when present, local architecture guides, and the closest existing implementation. Follow the [feature architecture](references/architecture.md). Read [packages and tooling](references/tooling.md) for Mason, dependencies, DI, routes, or generated files. Use the [implementation examples](references/implementation-examples.md) for feature widgets, a complete data flow, shared cache, or workspace wiring.

Resolve bundled references and scripts relative to this `SKILL.md`. Run Flutter and Dart commands from the target Flutter package root.

For an architecture review, report findings by file using the architecture checks. Apply changes when the user requests them.

1. Identify the owning feature, entry point, and data contract. Extend the existing feature for work inside its workflow and keep the `presentation/`, `domain/`, and `data/` code it needs together. Follow the project's paths, defaulting to `lib/features/<name>/` for new workflows. Reuse or extend the relevant shared domain module, which lives under `lib/shared/features/` in the default layout.
2. Start new features with the target project's configured generator. Use `make new_feature name=<snake_case>` when that Mason workflow is present. For a new screen without a project template, use the [bundled scaffold](references/tooling.md#bundled-scaffold). Complete the generated lifecycle and entry point and add the layers needed by the behavior.
3. Implement the request in the current session. Place extracted feature widgets in `presentation/widgets/`. Where the feature uses data, trace the operation from Page and Cubit through the use case and repository contract to the injected data source. Reuse configured clients and existing domain types, map DTOs in data, then wire DI and navigation at the feature's real entry point. Use the target app's packages and add dependencies only when the implementation needs them.
4. When adding or updating unit tests, follow the target project's test layout exactly. For a package with no established layout, mirror the source directories under `lib/` in `test/`. [Unit test layout and coverage](references/architecture.md#unit-tests)
5. Regenerate affected code, inspect the diff against [the architecture checks](references/architecture.md#verification), and fix findings introduced by the task. Format touched Dart files, run the project's analyzer and relevant tests, and report the behavior and commands verified.
