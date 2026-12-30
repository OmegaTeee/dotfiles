# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/). This repo isn't versioned, so entries collect under `[Unreleased]` until a dated section is cut.

## [Unreleased]

### Added
- **Link mode for the zsh config**: `scripts/sync-home.zsh --link` makes `~/.zshenv` and `~/.config/zsh` symlinks into the repo, so edits are live in the next shell and anything tools write there shows up in `git status`. Links are sticky across later syncs; `--copy` reverts to copies. `.zsh_sessions/` and `.zsh_history` under `config/zsh/` are gitignored. This Mac now uses link mode.
- **LocalWeave aliases**: `apps.d/50-localweave.zsh` (renamed from `50-prompthub.zsh`) provides `localweave-router`, `localweave-router-stop`, `localweave-health` and `localweave-logs` for `com.localweave.router` on :9100. The `prompthub-router`, `prompthub-router-stop`, `prompthub-health` and `prompthub-logs` aliases and `PROMPTHUB_HOME` are removed (PromptHub on :9090 is retired), and the deploy venv is no longer prepended to `PATH`.
- **`localweave-keys`**: runs `localweave keys` (`list`, `add`, `rotate`, `revoke`) in the LocalWeave deploy clone from any folder. It stops if the deployed version is too old to have the command.
- **Ornith harness on PATH**: `local/bin/ornith-harness` wrapper (canonical implementation in prompthub `utilities/ornith-harness`) installed by sync, plus `hask`/`hstatus` aliases in `30-llama-cpp.zsh`.
- **Serena shell adapter**: `scripts/serena-shell-adapter/` registers the external `shell-lsp` binary as Serena's `shell` language server (`.sh`/`.bash`/`.zsh`) via SolidLSP entry point, installed into Serena's uv venv; the dotfiles Serena project switched from `bash` to `shell`, so symbol tools now cover the zsh modules. Reinstall after `uv tool upgrade serena-agent`.
- **Command presence check**: `scripts/check-commands.zsh` verifies that every autoloaded function in `config/zsh/functions/` resolves and starts with `#autoload`, and that every alias defined in `core/`, `apps.d/` and `plugins.d/` exists after startup, including the generated `hr-<profile>-<action>` Headroom aliases. Expected names are read from the config itself, so new functions and aliases are covered without editing the check. Aliases whose names are built from variables outside `20-headroom.zsh` fail the check until it is taught about them. `test-in-colima.zsh` now runs it in place of a hard-coded check of three functions and two aliases.
- **Lint script**: `scripts/lint.zsh` runs `zsh -n` on every zsh file (including autoload functions and the zsh completion in `core/65-completions-ast-grep.sh`) and `shellcheck` on `scripts/*.sh`. It replaces the hand-written command list in the agent docs.
- **CI workflows**, matching the PromptHub repo: `.github/workflows/ci.yml` runs the lint script, a whitespace check on pull requests, and the full `test-in-colima.zsh` harness against the runner's Docker (`COLIMA_TEST_CONTEXT=default`). `.github/workflows/labeler.yml` with `.github/labeler.yml` labels pull requests by area, and `.github/dependabot.yml` keeps the actions updated weekly.
- **Copilot review and commit-message instructions**: `.github/review-instructions.md` holds a review checklist that puts renames and moves first: leftover call sites, completions, alias arrays, sync mappings, test checks, docs and settings paths. `.github/commit-message-instructions.md` sets the commit style. `.vscode/settings.json` already pointed at that file, but it didn't exist. `github.copilot.chat.reviewSelection.instructions` now points at the review checklist.
- **Serena onboarding memories** in `.serena/memories/` (`core`, `tech_stack`, `conventions`, `suggested_commands`, `task_completion`).
- **This changelog.**
- **llama-router aliases**: `lr-load`/`lr-unload`/`lr-status`/`lr-restart` shortcuts and a `LLAMA_ROUTER_URL` default in `30-llama-cpp.zsh`.

### Changed
- **`PH_ROUTER_URL` and the VS Code MCP bridge point at LocalWeave (:9100)**: `core/10-environment.zsh` exports `LOCALWEAVE_URL` (the name LocalWeave's tools read) and keeps `PH_ROUTER_URL` as an alias for it; `.mcp.json` runs `localweave-bridge.js` from the deploy clone instead of the retired PromptHub bridge on :9090, and drops the unused auth env vars.
- **`LLAMA_ROUTER_URL` defaults to `:9180`** in `30-llama-cpp.zsh` (was the dead `:18080`), and its comments point at the LocalWeave `llama-router` and `ornith-harness` packages.
- **Colima paths fixed**: `setup-colima-docker.sh` now writes Docker's `currentContext` as `colima-linux-vm` (this repo's default profile) instead of the default-profile `colima` context, and the `linux-vm` profile's `rootDisk` is 25 — the existing instance disk is 21 GiB and Colima refuses to shrink it, so `rootDisk: 20` made `colima start` fail fatally. Verified: `colima start -p linux-vm` succeeds and `test-in-colima.zsh` PASSes.
- **Bun global bin on PATH + OpenCode secret**: `20-path.zsh` adds `~/.cache/.bun/bin` (bun-global shims such as `claude`/`opencode-browser`; note it prepends ahead of `~/.bun/bin`), and `40-secrets.zsh` maps `OPENCODE_API_KEY` from the Keychain (item verified present; values never in repo). Cleaned junk lines from the secrets quick-start manual.
- **`test-in-colima.zsh` syntax step** now also checks autoload functions and `core/*.sh`.
- **Agent guidance consolidated in `AGENTS.md`**: fixed stale pre-XDG `.config/zsh/...` paths, moved the general tool guidance (Headroom, RTK, ast-grep, difft, scc) out of `CLAUDE.md`, and added a "where changes go" table, the rules that are easy to break, and a Serena section stating that it only covers bash files. `CLAUDE.md` now imports `AGENTS.md` with `@AGENTS.md` and keeps only Claude-specific notes.
- **`.github/copilot-instructions.md` rewritten**: it no longer recommends Serena for zsh code, follows `AGENTS.md`, and has a short review checklist. The Source Control "review changes" command reads this file, not the review-instructions setting.
- **`README.md` rewritten for clarity**, with the same sections. The testing section now describes the full command check, and a new continuous integration section was added.
- **`TODOs.md` refreshed** against the live system on 2026-11-20. Removed the finished install-method items (done by `sync-home.zsh`) and the validation-entry-point item (done by `scripts/lint.zsh` and CI). Added the still-relevant items from the July `docs/plans/CLI-MIGRATION-INVENTORY.md`, after checking each one: npm globals, broken pipx launchers, `~/.local/bin` provenance. Also added a new item about tools re-creating `~/.zshrc`.
- **Serena project renamed back to `dotfiles`**, matching the folder and the GitHub repo. The `dotfiles-staging` name only existed to avoid clashing with an old second clone at `~/code/dotfiles`, which is now retired (archived under `~/.local/state/dotfiles/archive/`). `colima-setup` no longer looks for the repo there.
- **VS Code workspace**: `.vscode/mcp.json` is now a symlink to a root `.mcp.json`, which defines the PromptHub bridge server. The token comes from `${env:PH_API_TOKEN}`, not from the file. Settings add Claude Code preferences and a Markdown preview stylesheet (`docs/markdown.css`). `.vscode/extensions.json` is reformatted.
- **`PH_DAEMON_MODEL` aligned to llama.cpp router aliases**: set to `daemon` with `LM_STUDIO_MODEL` set explicitly to the LM Studio id `lfm2-1.2b-tool` in `70-ai-clients.zsh`, and the duplicate `LM_STUDIO_API_URL` export removed there.
- **`home/zshenv`** shebang is now `#!/usr/bin/env zsh`.

### Removed
- **`PH_API_TOKEN` and `OPENAI_API_KEY`**: leftovers from PromptHub and an old Qwen Code setup, removed from `core/40-secrets.zsh` and `core/10-environment.zsh`. `with_secrets ai` no longer has a required Keychain entry.
- **`docs/plans/CLI-MIGRATION-INVENTORY.md`**: a July 2026 snapshot. Its still-valid items moved to `TODOs.md`.
- **Tracked `.DS_Store` files** (`.serena/`, `docs/`, `home/`). `.gitignore` already excluded them; these were committed before that rule.
- **`config/zsh/themes/`**: an unused symlink into the versioned Homebrew path `Cellar/powerlevel10k/1.20.0`, which would have broken on the next `brew upgrade`, and a byte-identical copy of Homebrew's `powerlevel10k.zsh-theme`. Nothing loaded either. `core/90-prompt.zsh` sources the theme from `/opt/homebrew/share/powerlevel10k`, which Homebrew repoints on upgrade.

### Fixed
- Colima uses the existing `~/.colima` directory explicitly when present, avoiding XDG discovery warnings. An explicit `COLIMA_HOME` still takes precedence.
- **XDG completions load**: `core/60-completions.zsh` now adds `${XDG_DATA_HOME:-~/.local/share}/zsh/site-functions` to `fpath`. Installers that follow XDG put completions there (zshellcheck's adds `_zshellcheck`), but their usual `fpath+=` line goes into `~/.zshrc`, which this setup never reads. Run `zsh-rebuild-completions` once so the cached completion dump picks up new entries.
- **Stale `PYTORCH_MPS_HIGH_WATERMARK_RATIO=0.8` removed**: with current PyTorch the low-watermark default (1.4) exceeds the high watermark (0.8), so any MPS tensor creation in a dotfiles shell crashed with `invalid low watermark ratio`. Reverted to the paired allocator defaults (1.7/1.4).
