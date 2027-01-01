# CLAUDE.md: p6df-core

Guidance for coding agents working in this repository. Everything here comes from this repo's own files.
Read [doc/architecture.md](doc/architecture.md) and [doc/hook_api.md](doc/hook_api.md) for the full reference.

## What this is

`p6df-core` is the kernel of the p6df zsh dotfiles framework. It owns bootstrap, module lifecycle, the `p6df`
CLI and the prompt. It is the only module loaded unconditionally. Every other module (`p6df-<name>`) is opt-in
via `p6df::user::modules`, which users define in `~/.zsh-me`. Helper libraries (`p6common` and friends) live
beside it and provide the `p6_*` utility functions.

Sibling repos are expected under `$P6_DFZ_SRC_P6M7G8_DOTFILES_DIR` (for example `p6common/`, `p6df-core/`).

## Repository layout

- `conf/zshrc`: entry point. Sources `lib/main.zsh` and calls `p6df::core::main::init`.
- `lib/*.zsh`: the framework, one topic per file (`module`, `modules`, `cli`, `path`, `env`, `aliases`,
  `completions`, `prompt`, `profile`, `theme`, `lang`, `homebrew`, `skills`, `internal`, `user`, `file`).
- `bin/p6df`: the CLI wrapper. It bootstraps `lib/` and calls `p6df::core::cli::run`.
- `conf/`: shell config templates (`zshenv`, `zshenv-xdg`, `zsh-me`).
- `doc/`: `architecture.md`, `hook_api.md`, `flow.md`.
- `t/cli.sh`: the test suite (p6common test harness).
- `README.md`: function index, partly generated from the doc comment blocks.

## Boot sequence

`p6df::core::main::init` in `lib/main.zsh` runs, in order:

1. `p6df::core::timing::init`, then `p6df::core::main::self::init`, which sources `lib/file.zsh`, creates
   `/tmp/p6`, loads every `lib/*.zsh`, then calls `p6df::core::modules::bootstrap::p6common`.
2. `p6df::core::user::init` loads `~/.zsh-me` (defines `p6df::user::modules`).
3. `p6df::core::path::init`, `path::cd::init` and `aliases::init` for core itself.
4. `p6df::core::prompt::init`, then `p6df::core::modules::init` (loads every configured module).
5. `p6df::core::theme::init`.

Per module, `p6df::core::module::init` (`lib/module.zsh`) bootstraps its `lib/`, loads it, recurses into its
dependencies, then runs the `env`, `path`, `cdpath`, `fpath`, `completions`, `aliases`, `langmgr` and `prompt`
init hooks in that order.

## Module contract

A module is a repo named `p6df-<name>` whose root holds a REQUIRED `init.zsh`. Optional: `conf/`, `lib/`
(bash/POSIX helpers), `libexec/` (standalone executables), `share/`, `README.md`.

- Hook functions are named `p6df::modules::<name>::<hook>`. `p6df::core::module::parse` computes the names
  from the repo name (it strips the `p6df-` prefix).
- `deps` is the only REQUIRED hook. It declares runtime dependencies (see `p6df::modules::<name>::deps`).
- Lifecycle hooks, all optional: `init`, `env::init`, `path::init`, `cdpath::init`, `fpath::init`,
  `completions::init`, `aliases::init`, `langmgr::init`, `prompt::init`.
- Install-time hooks, all optional: `home::symlinks`, `external::brews`, `langs`, `mcp`, `vscodes`,
  `vscodes::config`.
- Profile hooks, all optional: `profile::on`, `profile::off`, `profile::mod`, `prompt::mod::bottom`.
- Signatures, defaults and purposes per hook are in [doc/hook_api.md](doc/hook_api.md). Most take
  `(module, dir)`; `deps`, `external::brews`, `langs`, `vscodes`, `vscodes::config` and `prompt::init` take none.
- Prompt segments are registered via `p6df::core::prompt::line::add::*` (categories `lang`, `runtime`,
  `context`, `system`, `env`, `mod`, `mod_bottom`). Secrets and tokens are redacted before display.

## CLI

`bin/p6df [-D|-d] [-a] [cmd]` runs `p6df::core::module::<cmd> <module> <dir>`; with no module argument it
uses the current directory's repo name. `-a` runs the command across all modules, `-d` turns on `set -x`.
`bin/p6df help` lists every command, derived from the function names in `lib/module.zsh` (for example `status`,
`diff`, `pull`, `push`, `sync`, `doc`, `brews`, `langs`, `symlinks`). Adding a function there adds a command.

## Build and test locally

CI (`.github/workflows/build.yml`) calls `p6m7g8-actions/p6df-build@main` with `shellcheck: false`. That action
runs, in order: secrets scan, actionlint, markdownlint, yamllint, shellcheck (disabled here), cspell, then the
tests. Lint settings:

- markdownlint uses a repo `.markdownlint.*` file if present, else defaults with MD013 at 120 columns
  (also for code blocks). Keep every line in `*.md` at or under 120 columns.
- cspell is report-only (warnings do not fail the build), but keep new words spelled correctly.

Tests run `zsh p6common/bin/p6ctl test` with `P6_DFZ_SRC_P6M7G8_DOTFILES_DIR=.` and `TERM=xterm`, from a
directory where `p6common` and `p6df-core` are siblings. Tests are `t/*.sh` files using the p6common harness
(`p6_test_start`, `p6_test_run`, `p6_test_assert_run_rc`, `p6_test_finish`). Quick syntax check of the library:

```sh
for f in lib/*.zsh; do zsh -n "$f"; done
```

## Conventions

- Function names: `p6df::core::<topic>::<verb>` for framework internals, `p6df::modules::<name>::<hook>` for
  module hooks, `p6df::user::*` for user config. `p6_*` functions come from p6common; use them instead of
  raw shell where one exists (`p6_string_eq`, `p6_msg`, `p6_run_yield`, `p6_file_load`).
- Return with `p6_return_void`, `p6_return_str` and the other `p6_return_*` helpers, not bare `echo` or `return`.
- Every function has a doc comment block directly above it: a `#<` ... `#>` block with `Function:`, `Args:`,
  `Returns:` and `Environment:` entries, framed by lines of `#` characters. The README function index is
  derived from these, so keep them accurate when changing a signature.
- Files start with `# shellcheck shell=bash`. Locals are declared with `local` and named, for example
  `local module="$1"`.
- Commits and PR titles use Conventional Commits; branches are `type/short-description`.

## Do not

- Do not make another module load unconditionally; `p6df-core` is the only always-loaded module.
- Do not add a module hook without also documenting it in [doc/hook_api.md](doc/hook_api.md).
- Do not hard-code paths; use `$P6_DFZ_SRC_P6M7G8_DOTFILES_DIR`, `$P6_DFZ_SRC_DIR` and `$P6_DFZ_LIB_DIR`.
- Do not print or commit secrets or tokens; the prompt layer exists to redact them.
- Do not add network or module dependencies to code under test; `t/cli.sh` sources `lib/cli.zsh` directly and
  stubs what it needs to stay hermetic.
- Do not edit the managed workflow files under `.github/workflows/` here; they are distributed from
  `p6m7g8-actions/p6-gh-workflow-distribute`.
