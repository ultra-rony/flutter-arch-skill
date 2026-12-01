# Flutter Arch Skill

[![flutter-arch-skill on skills.sh](https://img.shields.io/badge/skills.sh-flutter--arch--skill-000000)](https://skills.sh/ultra-rony/flutter-arch-skill/flutter-arch-skill)

A portable, end-to-end architecture skill for building, extending, and reviewing Flutter features with **feature-first Clean Architecture**. It guides agents through feature ownership and scaffolding, the **Page → Cubit → UseCase → Repository → DataSource** flow, DI and navigation, and verification through the app's real entry point. It includes a screen scaffold, implementation examples, and architecture review checks. The same skill directory works with clients that support the Agent Skills format. [Agent Skills specification](https://agentskills.io/specification)

## Install

Use a coding agent that supports Agent Skills and a Flutter SDK compatible with your app. The `skills` CLI requires Node.js 22.20 or later. [Skills CLI](https://github.com/vercel-labs/skills#install-a-skill) · [Manual installation](#install-manually)

### Install with skills.sh

In a terminal, go to the workspace you open in your agent.

```sh
cd /path/to/flutter-workspace
npx skills add ultra-rony/flutter-arch-skill --skill flutter-arch-skill
```

1. Select your agent and choose **Project** when prompted for the installation scope. The installer may also offer `find-skills` as a separate, optional global installation.
2. After installation, run `npx skills list` from the same workspace and check for `flutter-arch-skill`.
3. Open the workspace in your agent. In Codex CLI or the IDE extension, use `$flutter-arch-skill` to select it explicitly. [Example requests](#use-the-skill) · [Codex invocation](https://learn.chatgpt.com/docs/build-skills#how-chatgpt-and-codex-use-skills)

### Project and global scope

**Project** uses the directory where you run the command. For Codex, the skill goes in `.agents/skills/flutter-arch-skill/`. The CLI records the installation in `skills-lock.json` at the workspace root. If you choose **Project** while in your home directory, the CLI uses your home directory as the workspace. [Skills installation reference](https://github.com/vercel-labs/skills/blob/main/docs/commands.md#installation-scope)

Add `--global` when you want the skill available across workspaces for your account.

```sh
npx skills add ultra-rony/flutter-arch-skill --skill flutter-arch-skill --global
npx skills list --global
```

In a monorepo, install at the workspace root your agent opens and name the Flutter package in your request. Flutter and Dart commands run from the package directory containing `pubspec.yaml` and `lib/`.

### Install manually

Choose one skills directory that your client reads. The locations below are relative to the project or workspace that the client opens.

| Client | Project skills directory | Invocation | Reference |
| --- | --- | --- | --- |
| Codex | `.agents/skills/` | `$flutter-arch-skill` | [Codex skills](https://learn.chatgpt.com/docs/build-skills#where-codex-loads-local-skills) |
| Claude Code | `.claude/skills/` | `/flutter-arch-skill` | [Claude Code skills](https://code.claude.com/docs/en/skills#choose-where-skills-load) |
| Cursor Agent | `.agents/skills/` or `.cursor/skills/` | Select `/flutter-arch-skill` in Agent chat | [Cursor skills](https://cursor.com/docs/skills#skill-directories) |
| GitHub Copilot in VS Code | `.github/skills/` | Select `/flutter-arch-skill` in chat | [VS Code skill locations](https://code.visualstudio.com/docs/agent-customization/agent-skills#skill-locations) |
| Gemini CLI | `.agents/skills/` or `.gemini/skills/` | Ask Gemini to use `flutter-arch-skill` | [Gemini CLI skills](https://geminicli.com/docs/cli/using-agent-skills/) |
| OpenCode | `.agents/skills/` or `.opencode/skills/` | Ask the agent to use `flutter-arch-skill` | [OpenCode skills](https://opencode.ai/docs/skills/) |
| Devin Local | `.agents/skills/` or `.devin/skills/` | `/flutter-arch-skill` | [Devin Local skills](https://docs.devin.ai/desktop/devin-local/customizations#skills) |

Copy the entire [`skills/flutter-arch-skill`](skills/flutter-arch-skill) folder to your client's skills directory. Run the following from the directory containing this README. Set `PROJECT_DIR` to your workspace and `SKILLS_DIR` to the location from the table.

```sh
SKILL_SOURCE="$PWD/skills/flutter-arch-skill"
PROJECT_DIR="$HOME/Projects/my_flutter_app"
SKILLS_DIR=".agents/skills"

mkdir -p "$PROJECT_DIR/$SKILLS_DIR"
cp -R "$SKILL_SOURCE" "$PROJECT_DIR/$SKILLS_DIR/"
cd "$PROJECT_DIR"
```

An installation in `.agents/skills/` looks like this.

```text
my_flutter_app/
├── .agents/
│   └── skills/
│       └── flutter-arch-skill/
│           ├── LICENSE
│           ├── SKILL.md
│           ├── references/
│           │   ├── architecture.md
│           │   ├── implementation-examples.md
│           │   └── tooling.md
│           └── scripts/
│               └── scaffold.dart
├── lib/
└── pubspec.yaml
```

Teams can commit the installed folder to share the same instructions. Codex, Cursor, Gemini CLI, OpenCode, and Devin Local can use one shared copy under `.agents/skills/`.

For another Agent Skills client, place the same folder in its documented skill location.

## Use the skill

Open the project in your client. Use the invocation from the table or ask for the skill by name in your request.

**Add a feature**

```text
Use flutter-arch-skill to add an order history screen in order_history. Open it from the profile screen and reuse the existing orders contract. Cover loading, empty, and error states.
```

**Extend a feature**

```text
Use flutter-arch-skill to update catalog so the selected filter survives app restarts. Use the existing settings repository and test that the filter is restored when the catalog opens.
```

**Review a feature**

```text
Use flutter-arch-skill to review packages/mobile/lib/features/order_history. Check whether the screen owns its Cubit, the repository receives its data source by contract, and the feature opens from the profile. Report findings by file.
```

For new workflows, include the entry point and the data contract if you know them. For changes to an existing feature, name its folder and describe the behavior you expect. The agent reads the applicable project instructions and nearby implementations, edits the owning feature, and verifies the result through the project's normal entry point.

## Architecture

Dependencies between layers point toward the domain. Presentation calls domain use cases, and the data layer implements domain repository contracts.

In the default layout, each user-facing workflow groups its `presentation/`, `domain/`, and `data/` code under `lib/features/<name>/`. Domain logic reused by several workflows lives under `lib/shared/features/<name>/`. Keep shared modules independent of the features that consume them.

`core/` holds DI, networking, and base use-case contracts. `shared/` also holds utilities, reusable widgets, and theming. `app/` holds routing and cross-feature composition. [Project structure](skills/flutter-arch-skill/references/architecture.md#ownership-and-file-layout)

| Layer | Responsibility |
| --- | --- |
| `presentation` | `pages/` composes the screen, `widgets/` holds feature-specific UI components, and `cubit/` owns feature actions, loading, results, and errors. |
| `domain` | Use cases coordinate operations through repository contracts and domain entities. New entities use Freezed. |
| `data` | Repository implementations receive an abstract DataSource. The DataSource contract and implementation share a file. JSON models use JsonSerializable and are mapped to domain entities in this layer. |
| Application integration | Register implementations by contract and connect the feature through the app's router or existing screen flow. The `BlocProvider` that creates a screen-scoped Cubit owns its disposal. |

The full guide covers dependency direction, file naming, DI, routing, and code generation. The examples trace message history from a signed-in workspace to an HTTP data source and show how an inbox renders cached conversations while loading fresh data. [Architecture reference](skills/flutter-arch-skill/references/architecture.md) · [Implementation examples](skills/flutter-arch-skill/references/implementation-examples.md)

The reference stack uses `flutter_bloc`, Freezed, JsonSerializable, GetIt with Injectable, and AutoRoute. Mason prepares feature files and Build Runner generates the annotated code. The package inventory lists the full runtime and development stack with example version constraints, plus the Mason CLI. Use the dependencies your feature needs from the target app's stack. [Package inventory](skills/flutter-arch-skill/references/tooling.md#package-inventory)

## Scaffold a new screen

The agent can scaffold the screen as part of your feature request. To create the shell yourself in a project with a Mason template and a `new_feature` target, run this from the Flutter package root.

```sh
make new_feature name=order_history
```

Fetch the brick first if the project requires it. For a Makefile with a `get_mason` target, use `make get_mason`. After generation, check the Cubit's lifetime against the screen or workspace that owns it. [Feature templates](skills/flutter-arch-skill/references/tooling.md#feature-templates)

For a project without a feature generator, the bundled script creates the Page, Cubit, and State. If `flutter_bloc` is missing from the target app, add it with `flutter pub add flutter_bloc` before using the scaffold. Run this from the Flutter package root and set `SKILL_DIR` to the installed folder containing `SKILL.md`.

```sh
SKILL_DIR="/path/to/flutter-workspace/.agents/skills/flutter-arch-skill"
dart "$SKILL_DIR/scripts/scaffold.dart" order_history
```

The script creates files under `lib/features/order_history/presentation/` and protects existing feature directories. For projects already using Injectable, append `--injectable` after the feature name to add `@injectable` to the generated Cubit. Pass `OrderHistoryCubit.new` or the project's DI factory as the Page's `createCubit` argument when wiring the route. Add domain and data files when the requested behavior needs them.

## Verify the changes

The skill instructs the agent to inspect the changed imports and contracts, verify DI and navigation, and check the naming and placement of new Dart files. If Freezed, JSON serialization, DI, or route declarations change, run the project's generator before analysis. A project using Build Runner typically runs `dart run build_runner build`.

Unit tests follow the target project's existing test layout and naming. When the package has no established layout, test paths mirror the source paths under `lib/` inside `test/`. [Unit test layout and coverage](skills/flutter-arch-skill/references/architecture.md#unit-tests)

From the target project, use its usual analysis and test commands. Adjust the formatting path to match the files you changed.

```sh
dart format lib/features/order_history
flutter analyze
flutter test
```

Exercise the requested workflow from its real entry point, such as opening the order history from the profile and checking the loading, empty, and error states. The agent should report the commands it ran and the behavior it verified.

## Update and troubleshoot

### Update or uninstall

For a CLI installation, use the same scope for listing, updating, and removing. Run project commands from the workspace where you installed the skill. [Skills CLI commands](https://github.com/vercel-labs/skills/blob/main/docs/commands.md)

| Action | Project | Global |
| --- | --- | --- |
| Verify | `npx skills list` | `npx skills list --global` |
| Update | `npx skills update flutter-arch-skill --project` | `npx skills update flutter-arch-skill --global` |
| Remove | `npx skills remove flutter-arch-skill` | `npx skills remove flutter-arch-skill --global` |

For a manual installation, replace the installed folder with the current copy to update it. Remove the installed folder to uninstall. If your client still shows an older copy, start a new agent session.

### Troubleshooting

| Symptom | What to check |
| --- | --- |
| The client cannot find the skill | Check that `flutter-arch-skill/SKILL.md` sits directly inside the skills directory from the table and open the workspace that contains it. In Gemini CLI, use `/skills reload` and then `/skills list` to check discovery. |
| The CLI lists the skill from your home directory | Check where you ran the installer and which scope you chose. Use `npx skills list` in the intended workspace for a project install or `npx skills list --global` for a user-level install. |
| A reference or script is missing | Copy the full skill directory, including `references/` and `scripts/`. |
| Mason cannot find the template | Check the brick in `mason.yaml` and the `new_feature` target, then run `mason get` from the package root. |
| The generated Cubit cannot resolve `flutter_bloc` | Confirm that `flutter_bloc` is declared in the target project's dependencies and run `flutter pub get`. |
| The scaffold reports an existing feature | Ask the agent to extend that feature using its existing name and files. |

## Contributing

See how to report issues, try a local copy of the skill, and verify scaffold changes. [Contributing guide](CONTRIBUTING.md)

## License

Distributed under the MIT License. [License](LICENSE)
