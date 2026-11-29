# Contributing to Flutter Arch Skill

Contributions are welcome, including clearer instructions, practical Flutter examples, and fixes to the bundled scaffold. [Code of Conduct](CODE_OF_CONDUCT.md)

## Report an issue

Open an issue and describe what you expected, what happened, and how to reproduce it. For an agent behavior issue, include the agent, the skill revision, the prompt, and the relevant parts of the target project's structure. For a scaffold or code generation issue, include the command, relevant SDK and package versions, and error output. Use a small example with any private project details removed. [GitHub issues](https://github.com/ultra-rony/flutter-arch-skill/issues)

## Make a change

Fork the repository, clone your fork, and create a branch. The editable skill lives under `skills/flutter-arch-skill/`.

| File or directory | Use it for |
| --- | --- |
| [`SKILL.md`](skills/flutter-arch-skill/SKILL.md) | When to use the skill and the steps an agent follows. |
| [`references/`](skills/flutter-arch-skill/references/) | Architecture rules, examples, and tooling guidance. |
| [`scripts/scaffold.dart`](skills/flutter-arch-skill/scripts/scaffold.dart) | The fallback generator for Page, Cubit, and State. |
| [`README.md`](README.md) | Installation, usage, and troubleshooting. |

Keep skill references relative to `SKILL.md` so they resolve in installed copies. When a change affects a documented workflow or command, update the corresponding example or instructions in the same pull request.

## Verify your change

GitHub Actions checks the scaffold's formatting, analyzes its Dart code, and exercises both generation modes and duplicate feature protection on pull requests. [Scaffold workflow](.github/workflows/scaffold.yml)

For changes to the skill's behavior, copy the full skill directory from your branch into a sample Flutter workspace. Start a fresh agent session and try a prompt that exercises the change. Check the resulting plan, review findings, or code against the expected behavior. [Manual installation](README.md#install-manually) · [Example prompts](README.md#use-the-skill)

For scaffold changes, run these commands from the repository root with the Flutter SDK's `dart` on your `PATH`. The scaffold runs in a temporary directory with the package layout it expects.

```sh
dart format --output=none --set-exit-if-changed skills/flutter-arch-skill/scripts/scaffold.dart
dart analyze skills/flutter-arch-skill/scripts/scaffold.dart

scaffold_script="$PWD/skills/flutter-arch-skill/scripts/scaffold.dart"
scratch_dir="$(mktemp -d)"
mkdir "$scratch_dir/lib"
printf 'name: scaffold_smoke_test\n' > "$scratch_dir/pubspec.yaml"

(
  cd "$scratch_dir" || exit 1
  dart "$scaffold_script" order_history
  dart "$scaffold_script" saved_items --injectable
)
```

Check that both feature directories contain a Page, Cubit, and State under `presentation/`, and that `SavedItemsCubit` has `@injectable`. Repeat the `order_history` command from the temporary directory and confirm it reports an existing feature and preserves the original files. If you change the generated Dart, also try it in a Flutter app with the required dependencies and run `flutter analyze` there.

## Open a pull request

Describe the problem, summarize the change, and include the checks you ran. Link any related issue. For changes to agent instructions, include the example prompt and the behavior you observed. For scaffold changes, show the generated file layout or an example of the changed output.
